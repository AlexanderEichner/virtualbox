#import "global.typ" : *

= Security Guide

== General Security Principles

    The following principles are fundamental to using any application securely.
    - *Keep software up-to-date*. One of the principles of good security practise is to keep all software versions and patches up-to-date.
      Activate the #product_name() update notification to get notified when a new #product_name() release is available.
      When updating #product_name(), do not forget to update the Guest Additions. Keep the host operating system as well as the guest operating system up-to-date.

    - *Restrict network access to critical services.* Use proper means, for instance a firewall, to protect your computer and your guests
      from accesses from the outside. Choosing the proper networking mode for VMs helps to separate host networking from the guest and vice versa.

    - *Follow the principle of least privilege.* The principle of least privilege states that users should be given the least amount of privilege
      necessary to perform their jobs. Always execute #product_name() as a regular user. We strongly discourage anyone from executing #product_name()
      with system privileges.

      Choose restrictive permissions when creating configuration files, for instance when creating #filepath[/etc/default/virtualbox],
      see #myref(<linux-install-opts>). Mode 0600 is preferred.

    - *Monitor system activity.* System security builds on three pillars: good security protocols, proper system configuration and system monitoring.
      Auditing and reviewing audit records address the third requirement. Each component within a system has some degree of monitoring capability.
      Follow audit advice in this document and regularly monitor audit records.


== Secure Installation and Configuration

=== Installation Overview

    The #product_name() base package should be downloaded only from a trusted source, for instance the official website
    #product_website(). The integrity of the package should be verified with the provided SHA256 checksum which can be
    found on the official website.

    General #product_name() installation instructions for the supported hosts can be found in #myref(<installation>).

    On Windows hosts, the installer can be used to disable USB support, support for bridged networking, support for host-only
    networking and the Python language binding. See #myref(<installation-windows>). All these features are enabled by default
    but disabling some of them could be appropriate if the corresponding functionality is not required by any virtual machine.
    The Python language bindings are only required if the #product_name() API is to be used by external Python applications.
    In particular USB support and support for the two networking modes require the installation of Windows kernel drivers on the host.
    Therefore disabling those selected features can not only be used to restrict the user to certain functionality but also to minimize
    the surface provided to a potential attacker.

    The general case is to install the complete #product_name() package. The installation must be done with system privileges.
    All #product_name() binaries should be executed as a regular user and never as a privileged user.

=== Post Installation Configuration

    Normally there is no post installation configuration of #product_name() components required.
    However, on Oracle Solaris and Linux hosts it is necessary to configure the proper
    permissions for users executing VMs and who should be able to access certain host resources.
    For instance, Linux users must be member of the _vboxusers_ group to be able to
    pass USB devices to a guest. If a serial host interface should be accessed from a VM,
    the proper permissions must be granted to the user to be able to access that device. The same applies to
    other resources like raw partitions, DVD/CD drives, and sound devices.


== Security Features

    This section outlines the specific security mechanisms offered by #product_name().

=== The Security Model

    One property of virtual machine monitors (VMMs) like #product_name() is to encapsulate a guest by executing it in a
    protected environment, a virtual machine, running as a user process on the host operating system.
    The guest cannot communicate directly with the hardware or other computers but only through the VMM.
    The VMM provides emulated physical resources and devices to the guest which are accessed by the guest operating system
    to perform the required tasks. The VM settings control the resources provided to the guest, for example the amount of
    guest memory or the number of guest processors and the enabled features for that guest. For example remote control,
    certain screen settings and others. See #myref(<settings-window>).

=== Secure Configuration of Virtual Machines

    Several aspects of a virtual machine configuration are subject to security considerations.

==== Networking

    The default networking mode for VMs is NAT which means that the VM acts like a computer
    behind a router, see #myref(<network-nat>).
    The guest is part of a private subnet belonging to this VM and the guest IP is not visible
    from the outside. This networking mode works without any additional setup and is sufficient
    for many purposes. Remember that NAT allows access to the host operating system's loopback
    interface.

    If bridged networking is used, the VM acts like a computer inside the same network as the host, see
    #myref(<network-bridged>). In this case, the guest has the same network access as the host and a firewall might be
    necessary to protect other computers on the subnet from a potential malicious guest as well as to protect the guest
    from a direct access from other computers. In some cases it is worth considering using a forwarding rule for a specific port
    in NAT mode instead of using bridged networking.

    Some setups do not require a VM to be connected to the public network at all. Internal networking, see #myref(<network-internal>),
    or host-only networking, see #myref(<network-hostonly>), are often sufficient to connect VMs among each other or to connect VMs only with
    the host but not with the public network.


==== Security of Remote VMs

    TODO #myref(<remotevm>)Remote VMs require security protocols in place to control access to the VM from the VRDP server providing access to it.
    You can change the security method using VBoxManage or the VM Settings in VirtualBox Manager, as described in #myref(<vrde-crypt>).

    The default security method is TLS, which requires certificates to operate.  You can set up custom certificates, or accept the default
    self-signed certificate. For more information, see #myref(<vrde-crypt>).


==== VRDP Remote Desktop Authentication

    You can optionally use various methods to configure RDP authentication. The "null" method is very insecure
    and should be avoided in a public network. See #myref(<vbox-auth>).


==== Clipboard

    The shared clipboard enables users to share data between the host and the guest. Enabling the clipboard in
    Bidirectional mode enables the guest to read and write the host clipboard. The Host to Guest mode and the Guest to
    Host mode limit the access to one direction. If the guest is able to access the host clipboard it can also
    potentially access sensitive data from the host which is shared over the clipboard.

    If the guest is able to read from or write to the host clipboard then a remote user connecting to the guest over
    the network will also gain this ability, which may not be appropriate. As a consequence, the shared clipboard is
    disabled for new machines.

==== Shared Folders

    If any host folder is shared with the guest then a remote user connected to the guest over the network can access
    these files too as the folder sharing mechanism cannot be selectively disabled for remote users.


==== CD/DVD Passthrough

    Enabling CD/DVD passthrough enables the guest to perform advanced operations on the CD/DVD drive, see #myref(<storage-cds>).
    This could induce a security risk as a guest could overwrite data on a CD/DVD medium.

==== USB Passthrough

    Passing USB devices to the guest provides the guest full access to these devices, see #myref(<settings-usb>).
    For instance, in addition to reading and writing the content of the partitions of an external USB disk the guest will be
    also able to read and write the partition table and hardware data of that disk.


=== Configuring and Using Authentication

    The following components of #product_name() can use passwords for authentication:
        - When using remote iSCSI storage and the storage server requires authentication,
          an initiator secret can optionally be supplied with the #userinput[VBoxManage storageattach] command.
          As long as no settings password is provided, by using the command line option #codeph[--settingspwfile],
          then this secret is stored _unencrypted_ in the machine configuration and is therefore potentially readable on the host.
          See #myref(<storage-iscsi>) and #myref(<vboxmanage-storageattach>).

        - When using the #product_name() web service to control an
          #product_name() host remotely, connections to the web service
          are authenticated in various ways. This is described in
          detail in the #product_name() Software Development Kit (SDK)
          reference. See #myref(<VirtualBoxAPI>).

=== Potentially Insecure Operations

=== Encryption

    The following components of #product_name() use encryption to protect sensitive data:

    - RDP data can optionally be encrypted. See #myref(<vrde-crypt>). Only the Enhanced RDP Security method (RDP5.2) with TLS
      protocol provides a secure connection. Standard RDP Security (RDP4 and RDP5.1) is vulnerable to a man-in-the-middle attack.

    - The data stored in disk images can optionally be encrypted. See #myref(<diskencryption>). This feature covers disk
      image content only. All other data for a virtual machine is stored unencrypted, including the VM's memory and device
      state which is stored as part of a saved state, both when created explicitly or part of a snapshot of a running VM.


== Security Recommendations

    This section contains security recommendations for specific issues. By default VirtualBox will configure the VMs to run in a
    secure manner, however this may not always be possible without additional user actions such as host OS or firmware configuration
    changes.


=== CVE-2018-3646

==== Disable Nested Paging

==== Flushing the Level 1 Data Cache

=== CVE-2018-12126, CVE-2018-12127, CVE-2018-12130, CVE-2019-11091

==== Buffer Overwriting and Disabling Hyper-Threading

    First, up-to-date CPU microcode is a prerequisite for the buffer overwriting (clearing) mitigations.
    Some host OSes may install these automatically, though it has traditionally been a task best performed by the system firmware.
    Please check with your system or mainboard manufacturer for the latest firmware update.

    This mitigation aims at removing potentially sensitive data from the affected buffers before running guest code.
    Since this means additional work each time the guest is scheduled, there might be some performance side effects.

    We recommend disabling hyper-threading (HT) on hosts affected by CVE-2018-12126 and CVE-2018-12127,
    because the affected sets of buffers are normally shared between thread pairs and therefore cause leaks between the threads.
    This is traditionally done from the firmware setup, but some OSes also offers ways disable HT. In some cases it may be disabled by default,
    but please verify as the effectiveness of the mitigation depends on it.

    The default action taken by #product_name() is to clear the affected buffers when a thread is scheduled to execute guest code,
    rather than on each VM entry. This reduces the performance impact, while making the assumption that the host OS will not handle
    security sensitive data from interrupt handlers and similar without taking precautions.

    The #userinput[VBoxManage modifyvm] command provides a more aggressive flushing option is provided by means of the #codeph[-\-mds-clear-on-vm-entry] option.
    When enabled the affected buffers will be cleared on every VM entry. The performance impact is greater than with the default option,
    though this of course depends on the workload. Workloads producing a lot of VM exits (like networking, VGA access, and similiar) will probably be most impacted.

    For users not concerned by this security issue, the default mitigation can be disabled using the #userinput[VBoxManage modifyvm name -\-mds-clear-on-sched off] command.

