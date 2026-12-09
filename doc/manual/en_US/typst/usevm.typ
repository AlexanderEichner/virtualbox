#import "global.typ" : *

= Working with Virtual Machines

    This chapter provides detailed steps for configuring an #product_name() virtual machine (VM). For an introduction to #product_name()
    and steps to get your first virtual machine running, see #myref(<about>).

    You have considerable latitude when deciding what virtual hardware to provide to the guest. Use virtual hardware to communicate with
    the host system or with other guests. For example, you can use virtual hardware in the following ways:

    - Have #product_name() present an ISO CD-ROM image to a guest system as if it were a physical CD-ROM.
    - Provide a guest system access to the physical network through its virtual network card.
    - Provide the host system, other guests, and computers on the Internet access to the guest system.


== Running a Virtual Machine

=== Virtual Machine Status Bar

=== Capturing and Releasing Keyboard and Mouse

=== Typing Special Characters

=== Soft Keyboard

==== Using the Soft Keyboard

==== Creating a Custom Keyboard Layout

=== Changing Removable Media

=== Resizing the VM's Window

=== Pausing a VM

=== Resetting a VM

=== Closing or Saving a VM


== Adding Virtual Machines

    - If you want to create a completely new VM, click #uicontrol[New] and follow the steps in #myref(<create-new-vm>).
    - If you already have a VM saved on your machine, you can add it to the machine list by clicking #uicontrol[Open].
    - If you have a VM on a different machine, you can import it by clicking #uicontrol[Import]. See TODO.
    - If you want to view an OCI instance from within <&vbox-mgr&>, see TODO.

== Importing and Exporting Virtual Machines

=== About the OVF Format

=== Importing an Appliance in OVF Format

=== Exporting an Appliance in OVF Format



== Removing and Moving Virtual Machines

== Cloning a Virtual Machine

    You can create a full copy or a linked copy of an existing VM. This copy is called a _clone_.
    You might use a cloned VM to experiment with a VM configuration, to test different guest OS levels, or to back up a VM.

    To clone a VM:
      + Check the #uicontrol[Expert] experience level is set. See #myref(<ui-experience-level>).
      + In #vbox_mgr(), click #uicontrol[Machines]. Ensure the VM you want to clone is not running.
      + Right-click the VM name in the #uicontrol[Machines] list, and choose #uicontrol[Clone...].
      + Enter the following details for the clone.
          - *Name:* A name for the cloned machine.
          - *Path:* Choose a location for the cloned virtual machine, otherwise #product_name() uses the default machines folder.
          - *MAC Address Policy:* Specifies whether to retain network card MAC addresses when cloning the VM.

            The *Generate New MAC Addresses For All Network Adapters* value assigns a new MAC address to each network card during cloning.
            This is the default setting. This is the best option when both the source VM and the cloned VM must operate on the same network.
            Other values enable you to retain the existing MAC addresses in the cloned VM.
          - *Keep Disk Names:* Retains the disk image names when cloning the VM.
          - *Keep Hardware UUIDs:* Retains the hardware universally unique identifiers (UUIDs) when cloning the VM.
      + Click #uicontrol[Next]. The *Clone Type* page is displayed.
      + The *Clone Type* option specifies whether to create a clone that is linked to the
        source VM or to create a fully independent clone:
          - *Full Clone:* Copies all dependent disk images to the new VM folder. A full clone can operate fully without the source VM.
          - *Linked Clone:* Creates new differencing disk images based on the source VM disk images. If you select the current state of
                            the source VM as the clone point, #product_name() creates a new snapshot.
      + Click #uicontrol[Next]. If your VM has snapshots and you chose Full Clone, use the *Snapshots* page to select the parts
        of the snapshot tree to clone with the VM.
          - *Current Machine State:* Clones the current state of the VM. Snapshots are not included.
          - *Everything:* Clones the current machine state and all its snapshots.

      + Click #uicontrol[Finish] to start the clone operation.

    The duration of the clone operation depends on the size and number of attached disk images. In addition, the
    clone operation saves all the differencing disk images of a snapshot.

    You can also use the #userinput[VBoxManage clonevm] command to clone a VM. See #myref(<vboxmanage-clonevm>).


== Managing VMs

=== Configure the Settings for a VM

    You may need to change the configuration of a Virtual Machine (VM) after it has been created. For example, you may want to add more memory.

    Be careful when changing VM settings. It is possible to change all VM settings after installing a guest OS, but
    certain changes might prevent a guest OS from functioning correctly if done after installation.

    To change the settings for a VM:

        + Select the VM in the #uicontrol[Machines] list.
        + Ensure the VM is Powered off, not Running or Saved. You can't change fundamental characteristics of the VM if it is running.
        + Click #uicontrol[Settings] to see the current configuration for the VM, and change the parameters as required.

    The parameters are described in detail in #myref(<settings-window>).

    Even more parameters are available when using the <userinput>VBoxManage</userinput> command line interface. See #myref(<vboxmanage>).


=== Using VM Groups


== Snapshots

=== Taking, Restoring, and Deleting Snapshots

=== Snapshots Contents


== Emulated Hardware

== Paravirtualization Providers

== Nested Paging and VPIDs

== Virtual Machine Settings <settings-window>

== General Settings

=== Identity Tab

=== Features Tab

=== Description Tab

=== Disk Encryption Tab

== System Settings

=== Motherboard Tab

=== Processor Tab

=== Acceleration Tab

== Display Settings <settings-display>

=== Screen Tab

=== Remote Display Tab

=== Recording Tab

== Storage Settings

== Audio Settings

== Network Settings <settings-network>

== Serial Ports

== USB Support

=== USB Settings <settings-usb>

=== Implementation Notes for Windows and Linux Hosts

    On Windows hosts, a kernel mode device driver provides USB proxy support. It implements both a USB monitor, which enables #product_name()
    to capture devices when they are plugged in, and a USB device driver to claim USB devices for a particular virtual machine.
    System reboots are not necessary after installing the driver. Also, you do not need to replug devices for #product_name() to claim them.

    On supported Linux hosts, #product_name() accesses USB devices through special files in the file system. When #product_name() is installed,
    these are made available to all users in the #codeph[vboxusers] system group. In order to be able to access USB from guest systems,
    make sure that you are a member of this group.


== Shared Folders

== User Interface

== Alternative Firmware (UEFI)

=== Video Modes in EFI

=== Specifying Boot Arguments

== Monitoring of Virtual Machines

=== Resources

=== Session Information Dialog

=== The Log Viewer




