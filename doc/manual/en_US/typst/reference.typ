#import "global.typ" : *

= Reference

== Experimental Features

=== Windows on Arm Hosts

    The installation package for Windows 11 includes the ability to run Oracle VirtualBox on an Arm host processor.

    This feature is experimental.


=== macOS Guests

=== CD/DVD Passthrough

    The standard CD/DVD emulation enables reading of standard data CD and DVD formats only.
    As an experimental feature, for additional capabilities, it is possible to give the guest
    direct access to the CD/DVD host drive by enabling _passthrough_ mode. Depending on the host hardware,
    this may potentially enable the following things to work:

    - CD/DVD writing from within the guest, if the host DVD drive is a CD/DVD writer
    - Playing audio CDs
    - Playing encrypted DVDs

    To enable host drive passthrough you can use the #codeph[-\-passthrough] option of the #userinput[VBoxManage storageattach] command.
    See #myref(<vboxmanage-storageattach>).

    Even if passthrough is enabled, unsafe commands, such as updating the drive firmware, will be blocked.
    Video CD formats are never supported, not even in passthrough mode, and cannot be played from a virtual machine.

    On Oracle Solaris hosts, passthrough requires running #product_name() with real root permissions due to security measures
    enforced by the host.


=== PC Speaker Passthrough

=== Virtual I/O Device SCSI Hard Disk Controller

=== Access iSCSI Targets Using Internal Networking

== #product_name() Privacy Information
