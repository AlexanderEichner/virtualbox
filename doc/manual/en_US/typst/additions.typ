#import "global.typ" : *
#import "@preview/calloutly:1.2.1" : note

= Guest Additions <guest-additions>

== Introduction to Guest Additions

== Installing Guest Additions <guestadd-install>

=== Guest Additions for Windows

    The #product_name() Windows Guest Additions are designed to be installed in a virtual machine running a
    Windows operating system. The Windows Guest Additions will run on VMs running these versions of Windows.
    See also #myref(<host-guest-matrix>).

    #section[Arm64 VMs]
     - Microsoft Windows 11

    #section[x86 and x86_64 VMs]
    - Microsoft Windows 11
    - Microsoft Windows Server 2022
    - Microsoft Windows 10 (all builds)
    - Microsoft Windows Server 2019
    - Microsoft Windows Server 2016
    - Microsoft Windows 8.1 (all editions)
    - Microsoft Windows Server 2012R2
    - Microsoft Windows 8 (all editions)
    - Microsoft Windows Server 2012
    - Microsoft Windows 7 (all editions)
    - Microsoft Windows Server 2008R2
    - Microsoft Windows Vista (all editions)
    - Microsoft Windows Server 2008
    - Microsoft Windows XP (any service pack)
    - Microsoft Windows Server 2003 (any service pack)
    - Microsoft Windows 2000 (any service pack)
    - Microsoft Windows NT 4.0 (any service pack)


==== Installing the Windows Guest Additions

==== Updating the Windows Guest Additions

    Windows Guest Additions can be updated by running the installation program again, or by selecting #uicontrol[Devices], and then #uicontrol[Upgrade Guest Additions...]
    This replaces the previous Additions drivers with updated versions.

    Alternatively, you can also open the Windows Device Manager and select #uicontrol[Update Driver...] for the following devices:
        - #product_name() Graphics Adapter
        - #product_name() System Device

    For each, choose the option to provide your own driver, click #uicontrol[Have Disk] and navigate to the CD-ROM drive with the Guest Additions.


==== Installing the Code Signing Certificates

    To avoid popups when performing an unattended installation of the #product_name() Guest Additions,
    the code signing certificates used to sign the drivers needs to be installed in the correct certificate
    stores on the guest operating system. If you do not do this, the installation will prompt you before the
    installation of each driver.

    The certificates are stored for you if installing Guest Additions as part of the Windows unattended
    installation when creating a new VM. If you are automating the installation of Guest Additions yourself,
    you first need to install the code signing certificates on the VM.

    Use the #filepath[VBoxCertUtil.exe] utility from the #filepath[cert] folder on the Guest Additions installation CD.

    #note[
          On some legacy Windows versions, such as Windows 2000 and Windows XP, the user intervention popups mentioned above are always displayed,
          even after importing the Oracle certificates.
         ]

    + Log in as Administrator on the guest.
    + Mount the #product_name() Guest Additions ISO.
    + Open a command line window on the guest and change to the #filepath[cert] folder on the #product_name() Guest Additions CD.
    + Run the following command:
      ```bash
      VBoxCertUtil.exe add-trusted-publisher vbox*.cer --root vbox*.cer
      ```
      This command installs the certificates to the certificate store. When installing the same certificate more than once, an appropriate error will be displayed.

==== Automated Windows System Preparation

==== Manual File Extraction <windows-guest-file-extraction>

    If you would like to install the files and drivers manually, you can extract the files from the Windows Guest Additions setup as follows:
    ```bash
VBoxWindowsAdditions.exe /extract
    ```

     To explicitly extract the Windows Guest Additions for another platform than the current running one, such as 64-bit files on a 32-bit system,
     you must use the appropriate platform installer. Use #filepath[VBoxWindowsAdditions-x86.exe] or #filepath[VBoxWindowsAdditions-amd64.exe]
     with the #codeph[/extract] parameter.


=== Guest Additions for Linux

    The #product_name Guest Additions for Linux are a set of device drivers and system applications that
    may be installed in the guest operating system. The Linux Guest Additions will run on VMs running these
    versions of Linux. See also #myref(<host-guest-matrix>).

    #section[Arm64 VMs]

    - Oracle Linux 8 and later, including UEK kernels

    \
    #section[x86 and x86_64 VMs]

    - Oracle Linux 5 and later, including UEK kernels
    - Fedora Core 4 and later
    - Red Hat Enterprise Linux version 3 and later
    - SUSE and openSUSE Linux version 9 and later
    - Ubuntu version 5.10 and later

    The guest additions may also work on other distributions.

==== Installing the Linux Guest Additions

    To install the guest additions:
    + Prepare your guest system for building external kernel modules. Follow the steps in #myref(<external-kernel-modules>), on your Linux VM instead of on a Linux host system.
    + Insert the <filepath>VBoxGuestAdditions.iso</filepath> CD file into your Linux guest's virtual CD-ROM drive. See #myref(<guestadd-install>).
    + Change to the directory where your CD-ROM drive is mounted and run the following command as root:
        ```bash
sh ./VBoxLinuxAdditions.run
        ```

    + If you suspect that something has gone wrong, check that your VM is set up correctly and run the following command as root:
        ```bash
rcvboxadd setup
        ```

      To check if drivers were loaded, and the versions of the loaded drivers match the installation version of the Guest Additions, run the following command as root:
        ```bash
rcvboxadd status-kernel
        ```

      To check if the VBoxService is running, run the following command as root:
        ```bash
rcvboxadd status-user
        ```

==== Manual Setup of Selected Guest Services on Linux

==== Linux Guest Screen Resizing

==== Updating the Linux Guest Additions

    The Guest Additions can simply be updated by going through the installation procedure again with an updated CD-ROM image.
    This will replace the drivers with updated versions. There is no need to reboot unless the VM is using VBoxVGA or VBoxSVGA graphics.

    Some Linux distributions already come with all or part of the #product_name() Guest Additions. You may choose to keep the distribution's
    version of the Guest Additions but these are often out of date and limited in functionality, so we recommend replacing them with the
    Guest Additions that come with #product_name().

    The #product_name() Linux Guest Additions installer tries to detect an existing installation and replace them but depending on how
    the distribution integrates the Guest Additions, this may require some manual interaction. Take a snapshot of the virtual machine before
    replacing preinstalled Guest Additions.


==== Uninstalling the Linux Guest Additions

    If you have a version of the Guest Additions installed on your virtual machine and want to remove it without installing new ones,
    you can do so by inserting the Guest Additions CD image into the virtual CD-ROM drive as described in #myref(<guestadd-install>).
    Then run the installer for the current Guest Additions with the #codeph[uninstall] parameter from the path that the CD image is
    mounted on in the guest, as follows:
    ```bash
sh ./VBoxLinuxAdditions.run uninstall
    ```

    While this will normally work without issues, you may need to do some manual cleanup of the guest in some cases,
    especially of the XFree86Config or xorg.conf file. In particular, if the Additions version installed or the guest
    operating system were very old, or if you made your own changes to the Guest Additions setup after you installed them.

    You can uninstall the Additions as follows:
    ```bash
/opt/VBoxGuestAdditions-version/uninstall.sh
    ```

    Where #filepath[/opt/VBoxGuestAdditions-#varname[version]] is the Guest Additions installation directory.


=== Guest Additions for Oracle Solaris

    The #product_name() Guest Additions for Oracle Solaris take the form of a set of device drivers and system applications
    which may be installed in the guest operating system.

    The Solaris Guest Additions will run on VMs running these versions of Solaris. See also #myref(<host-guest-matrix>).

    - Oracle Solaris 11, including Oracle Solaris 11 Express
    - Oracle Solaris 10 4/08 and later

    The Guest Additions may work with other distributions that are based on comparable software releases.


==== Installing the Oracle Solaris Guest Additions

    Follow the steps in #myref(<guestadd-install>).

    If the CD-ROM drive on the guest does not get mounted, as seen with some versions of Oracle Solaris 10,
    run the following command as root:
    ```bash
svcadm restart volfs
    ```

    Change to the directory where your CD-ROM drive is mounted and run the following command as root:
    ```bash
pkgadd -G -d ./VBoxSolarisAdditions.pkg
    ```

    Choose *1* and confirm installation of the Guest Additions package. After the installation is complete,
    log out and log in to X server on your guest, to activate the X11 Guest Additions.


==== Uninstalling the Oracle Solaris Guest Additions

    The Oracle Solaris Guest Additions can be safely removed by removing the package from the guest.
    Open a root terminal session and run the following command:
    ```bash
pkgrm SUNWvboxguest
    ```


==== Updating the Oracle Solaris Guest Additions

    The Guest Additions should be updated by first uninstalling the existing Guest Additions and then
    installing the new ones. Attempting to install new Guest Additions without removing the existing ones is not possible.


=== Guest Additions for OS/2

    #product_name() also includes a set of drivers that improve running OS/2 in a virtual machine. Due to restrictions of OS/2 itself,
    this variant of the Guest Additions has a limited feature set. Specifically, seamless windows and automatic guest resizing are not
    implemented in Guest Additions for OS/2 because of inherent limitations of the OS/2 graphics system.

    The OS/2 Guest Additions are provided on the same ISO CD-ROM as those for the other platforms. Mount the ISO in OS/2 as described
    in #myref(<guestadd-install>). The OS/2 Guest Additions are located in the directory #filepath[\\OS2].

    We do not provide an automatic installer. See the #filepath[readme.txt] file in the CD-ROM directory,
    which describes how to install the OS/2 Guest Additions manually.

