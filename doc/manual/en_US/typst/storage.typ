#import "global.typ" : *

= Virtual Storage

== Hard Disk Controllers

== Disk Image Files (VDI, VMDK, VHD, HDD)

== The Virtual Media Manager

=== Creating a Virtual Hard Disk Image

=== Creating a Virtual Optical Disk Image

=== Creating a Virtual Floppy Disk Image


== Special Image Write Modes

== Differencing Images

== Cloning Disk Images

    You can duplicate hard disk image files on the same host to quickly produce a second virtual machine with the same OS setup.
    However, you should _only_ make copies of virtual disk images using the utility supplied with #product_name().
    See #myref(<vboxmanage-clonemedium>). This is because #product_name() assigns a UUID to each disk image, which is also stored inside the image,
    and #product_name() will refuse to work with two images that use the same number. If you do accidentally try to reimport a disk image which you copied normally,
    you can make a second copy using the #userinput[VBoxManage clonevm] command and import that instead.

    Note that Linux distributions identify the boot hard disk from the ID of the drive. The ID #product_name() reports for a drive
    is determined from the UUID of the virtual disk image. So if you clone a disk image and try to boot the copied image the guest
    might not be able to determine its own boot disk as the UUID changed. In this case you have to adapt the disk ID in your boot loader script, for
    example #filepath[/boot/grub/menu.lst]. The disk ID looks like the following:
    ```
scsi-SATA_VBOX_HARDDISK_VB5cfdb1e2-c251e503
    ```

    The ID for the copied image can be determined as follows:
    ```bash
hdparm -i /dev/sda
    ```


== Host Input/Output Caching

== Limiting Bandwidth for Disk Images

== CD/DVD Support <storage-cds>

== iSCSI Servers <storage-iscsi>


== vboximg-mount: A Utility for FUSE Mounting a Virtual Disk Image

=== Viewing Detailed Information About a Virtual Disk Image

=== Mounting a Virtual Disk Image

