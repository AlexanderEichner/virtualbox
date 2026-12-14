#import "global.typ" : *
#import "@preview/calloutly:1.2.1" : note, caution

#show raw.where(lang: "bash"): r => {
  show "@VM-name":             it => varname(it.text.slice(1))
  show "@property":            it => varname(it.text.slice(1))
  show "@value":               it => varname(it.text.slice(1))
  show "@autostart-directory": it => varname(it.text.slice(1))
  show "@user":                it => varname(it.text.slice(1))
  show "@password-file":       it => varname(it.text.slice(1))
  show "@VM name or UUID":     it => varname(it.text.slice(1))
  show "@path-to-table":       it => varname(it.text.slice(1))
  show "@uuid":                it => varname(it.text.slice(1))
  show "@file":                it => varname(it.text.slice(1))
  show "@filename":            it => varname(it.text.slice(1))
  show "@cipher-ID":           it => varname(it.text.slice(1))
  show "@ID":                  it => varname(it.text.slice(1))
  show "@password":            it => varname(it.text.slice(1))
  show "@unique-name":         it => varname(it.text.slice(1))
  show "@port":                it => varname(it.text.slice(1))
  show "@device-server":       it => varname(it.text.slice(1))
  show "@address":             it => varname(it.text.slice(1))
  show "@device uuid":         it => varname(it.text.slice(1))
  show "@alias":               it => varname(it.text.slice(1))
  show "@host_path":           it => varname(it.text.slice(1))
  show "@settings":            it => varname(it.text.slice(1))
  r
}


= Advanced Topics

== Automated Guest Logins

    #product_name() provides Guest Addition modules for Windows, Linux, and Oracle Solaris to enable automated logins on the guest.

    When a guest operating system is running in a virtual machine, it might be required to perform coordinated and
    automated logins using credentials passed from the host. Credentials are user name, password, and domain name,
    where each value might be empty.


=== Automated Windows Guest Logins

    Windows provides a modular system login subsystem, called Winlogon, which can be customized and extended by means
    of so-called GINA (Graphical Identification and Authentication) modules. In Windows Vista and later releases, the
    GINA modules were replaced with a new mechanism called credential providers. The #product_name() Guest Additions
    for Windows come with both, a GINA and a credential provider module, and therefore enable any Windows guest to perform
    automated logins.

    To activate the #product_name() GINA or credential provider module, install the Guest Additions using the command line
    switch #codeph[/with_autologon]. All the following manual steps required for installing these modules will be
    then done by the installer.

    To manually install the #product_name() GINA module, extract the Guest Additions as shown in #myref(<windows-guest-file-extraction>),
    and copy the #filepath[VBoxGINA.dll] file to the Windows #filepath[SYSTEM32] directory. In the registry, create the
    following key with a value of #filepath[VBoxGINA.dll]:
    ```
    HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\GinaDLL
    ```

    #note[
        The #product_name() GINA module is implemented as a wrapper around the #filepath[MSGINA.DLL] standard Windows GINA module.
        As a result, it might not work correctly with third-party GINA modules.
         ]

    To manually install the #product_name() credential provider module, extract the Guest Additions as shown in #myref(<windows-guest-file-extraction>)
    and copy the #filepath[VBoxCredProv.dll] file to the Windows #filepath[SYSTEM32] directory. In the registry, create the following keys:
    ```
HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\Credential Providers\{275D3BCC-22BB-4948-A7F6-3A3054EBA92B}
HKEY_CLASSES_ROOT\CLSID\{275D3BCC-22BB-4948-A7F6-3A3054EBA92B}
HKEY_CLASSES_ROOT\CLSID\{275D3BCC-22BB-4948-A7F6-3A3054EBA92B}\InprocServer32
    ```

    All default values, the key named <codeph>Default</codeph>, must be set to <codeph>VBoxCredProv</codeph>.

    Create the following string and assign it a value of <codeph>Apartment</codeph>.
    ```
HKEY_CLASSES_ROOT\CLSID\{275D3BCC-22BB-4948-A7F6-3A3054EBA92B}\InprocServer32\ThreadingModel
    ```

    To set credentials, use the following command on a _running_ VM:
    ```bash
VBoxManage controlvm "Windows XP" setcredentials "John Doe" "secretpassword" "DOMTEST"
    ```

    While the VM is running, the credentials can be queried by the #product_name() login modules, GINA or credential provider,
    using the #product_name() Guest Additions device driver. When Windows is in _logged out_ mode, the login modules will constantly
    poll for credentials and if they are present, a login will be attempted. After retrieving the credentials, the login modules will
    erase them so that the above command will have to be repeated for subsequent logins.

    For security reasons, credentials are not stored in any persistent manner and will be lost when the VM is reset.
    Also, the credentials are write-only. There is no way to retrieve the credentials from the host side. Credentials
    can be reset from the host side by setting empty values.

    Depending on the Windows guest version, the following restrictions apply:
    - For *Windows XP guests:* The login subsystem needs to be configured to use the
      classic login dialog, as the #product_name() GINA module does not
      support the Windows XP-style welcome dialog.

    - *Windows Vista, Windows 7, Windows 8, Windows 10 and Windows 11 guests:* The login subsystem does not
      support the so-called Secure Attention Sequence, #codeph[Ctrl+Alt+Del]. As a result, the guest's group
      policy settings need to be changed to not use the Secure Attention Sequence. Also, the user name given is
      only compared to the true user name, not the user friendly name. This means that when you rename a user,
      you still have to supply the original user name as Windows never renames user accounts internally.

    - Automatic login handling of the built-in *Windows Remote Desktop Service*, formerly known as Terminal Services, is disabled by default.
      To enable it, create the following registry key with a #codeph[DWORD] value of #codeph[1]:
      ```
HKEY_LOCAL_MACHINE\SOFTWARE\Oracle\VirtualBox Guest Additions\AutoLogon
      ```

    The following command forces #product_name() to keep the credentials after they were read by the guest and on VM reset:
    ```bash
VBoxManage setextradata "Windows XP" VBoxInternal/Devices/VMMDev/0/Config/KeepCredentials 1
    ```

    Note that this is a potential security risk, as a malicious application running on the guest could request this
    information using the proper interface.


=== Automated Linux and UNIX Guest Logins <autologon-unix>

    #product_name() provides a custom PAM module (Pluggable Authentication
    Module) which can be used to perform automated guest logins on platforms which support this framework. Virtually
    all modern Linux and UNIX distributions rely on PAM.

    For automated logins on Ubuntu, or Ubuntu-derived, distributions using LightDM as the display manager. See #myref(<autologon-unix-lightdm>).

    The #filepath[pam_vbox.so] module itself _does not_ do an actual verification of the credentials
    passed to the guest OS. Instead it relies on other modules such as #filepath[pam_unix.so] or
    #filepath[pam_unix2.so] down in the PAM stack to do the actual validation using the credentials
    retrieved by #filepath[pam_vbox.so]. Therefore #filepath[pam_vbox.so] has to be on top of the
    authentication PAM service list.

    #note[
        The #filepath[pam_vbox.so] module only supports the #codeph[auth] primitive. Other primitives
        such as #codeph[account], #codeph[session], or #codeph[password] are not supported.
         ]

    The #filepath[pam_vbox.so] module is shipped as part of the Guest Additions but it is not installed or
    activated on the guest OS by default. In order to install it, it has to be copied from
    #filepath[/opt/VBoxGuestAdditions-#varname[version]/other/] to the security modules
    directory. This is usually #filepath[/lib/security/] on 32-bit Linux guests or
    #filepath[/lib64/security/] on 64-bit Linux guests. Please refer to your guest OS documentation for
    the correct PAM module directory.

    For example, to use #filepath[pam_vbox.so] with a Ubuntu Linux guest OS and the GNOME Desktop Manager
    (GDM) to log in users automatically with the credentials passed by the host, configure the guest OS as follows:
        + Copy the #filepath[pam_vbox.so] module to the security modules directory. In this case, #filepath[/lib/security].
        + Edit the PAM configuration file for GDM, found at #filepath[/etc/pam.d/gdm]. Add the line
            #codeph[auth requisite pam_vbox.so] at the top. Additionally, in most Linux distributions there is a
          file called #filepath[/etc/pam.d/common-auth]. This file is included in many other services, like
          the GDM file mentioned above. There you also have to add the line #codeph[auth requisite pam_vbox.so]. </p>
        + If authentication against the shadow database using #filepath[pam_unix.so] or
          #filepath[pam_unix2.so] is required, the argument #codeph[try_first_pass] for
          #filepath[pam_unix.so] or #codeph[>use_first_pass] for #filepath[pam_unix2.so] is
          needed in order to pass the credentials from the #product_name() module
          to the shadow database authentication module. For Ubuntu, this must be added to
          #filepath[/etc/pam.d/common-auth], to the end of the line referencing
          #filepath[pam_unix.so]. This argument tells the PAM module to use credentials already present in
          the stack, such as the ones provided by the #product_name() PAM module.

    #caution[An incorrectly configured PAM stack can effectively prevent you from logging into your guest system.]

    To make deployment easier, you can pass the argument #codeph[debug] right after the
    #filepath[pam_vbox.so] statement. Debug log output will then be recorded using syslog.

    #note[
        By default, #userinput[pam_vbox] does not wait for credentials to arrive from the host. When a login
        prompt is shown, for example by GDM/KDM or the text console, and #userinput[pam_vbox] does not yet
        have credentials it does not wait until they arrive. Instead the next module in the PAM stack, depending on the
        PAM configuration, will have the chance for authentication.
         ]

    #userinput[pam_vbox] supports various guest property parameters that are located in
    #filepath[/VirtualBox/GuestAdd/PAM/]. These parameters allow #userinput[pam_vbox] to wait for credentials to be
    provided by the host and optionally can show a message while waiting for those. The following guest properties can be set:

        - #codeph[CredsWait]: Set to 1 if #userinput[pam_vbox] should start waiting until
          credentials arrive from the host. Until then no other
          authentication methods such as manually logging in will be
          available. If this property is empty or gets deleted no
          waiting for credentials will be performed and
          #userinput[pam_vbox] will act like before. This
          property must be set read-only for the guest (#codeph[RDONLYGUEST]).

        - #codeph[CredsWaitAbort]: Aborts waiting for credentials when set to any value. Can be set from host and
          the guest.

        - #codeph[CredsWaitTimeout]: Timeout, in seconds, to
          let #userinput[pam_vbox] wait for credentials to
          arrive. When no credentials arrive within this timeout,
          authentication of #userinput[pam_vbox] will be set to
          failed and the next PAM module in chain will be asked. If
          this property is not specified, set to 0 or an invalid
          value, an infinite timeout will be used. This property must
          be set read-only for the guest(#codeph[RDONLYGUEST]).

    To customize #userinput[pam_vbox] further there are the following guest properties:
        - #codeph[CredsMsgWaiting]: Custom message showed while pam_vbox is waiting for credentials from the host.
          This property must be set read-only for the guest (#codeph[RDONLYGUEST]).
        - #codeph[CredsMsgWaitTimeout]: Custom message showed when waiting for credentials by
          #userinput[pam_vbox] has timed out. For example, they did not arrive within time. This property must be set
          read-only for the guest (#codeph[RDONLYGUEST]).

    #note[
        If a #userinput[pam_vbox] guest property does not have the correct flag set
        (#codeph[RDONLYGUEST]) the property is ignored and, depending on the property, a default value will be
        used. This can result in pam_vbox not waiting for credentials. Consult the appropriate syslog file for more
        information and use the #codeph[debug] option.
         ]

==== #product_name() Greeter for Ubuntu/LightDM <autologon-unix-lightdm>

    #product_name() comes with a greeter module, named #userinput[vbox-greeter], that can be used with LightDM.
    LightDM is the default display manager for Ubuntu Linux and therefore can also be used for automated guest logins.

    #userinput[vbox-greeter] does not need the #userinput[pam_vbox] module described in
    #myref(<autologon-unix>) in order to function. It comes with its own authentication mechanism provided by LightDM.
    However, to provide maximum flexibility both modules can be used together on the same guest.

    As with the #userinput[pam_vbox] module, #userinput[vbox-greeter] is shipped as part of the Guest Additions but
    it is not installed or activated on the guest OS by default. To install #userinput[vbox-greeter] automatically upon
    Guest Additions installation, use the #codeph[-\-with-autologon] option when starting the #userinput[VBoxLinuxAdditions.run] file:
    ```bash
./VBoxLinuxAdditions.run -- --with-autologon
    ```

    For manual or postponed installation, copy the #filepath[vbox-greeter.desktop] file from
    #filepath[/opt/VBoxGuestAdditions-#varname[version]/other/] to the #filepath[xgreeters] directory, which is usually
    #filepath[/usr/share/xgreeters/]. See your guest OS documentation for the name of the correct LightDM greeter directory.

    The #userinput[vbox-greeter] module is installed by the #product_name() Guest Additions installer and is located in
    #filepath[/usr/sbin/]. To enable #userinput[vbox-greeter] as the standard greeter module, edit the file #filepath[/etc/lightdm/lightdm.conf]
    as follows:
    ```
[SeatDefaults]
greeter-session=vbox-greeter
    ```

    #note[
         - The LightDM server must be fully restarted in order for #userinput[vbox-greeter] to be used as
           the default greeter. As #codeph[root] on Ubuntu, run #userinput[service lightdm --full-restart] or restart the guest.

         - #userinput[vbox-greeter] is independent of the graphical session you choose, such as Gnome, KDE, or
          Unity. However, #userinput[vbox-greeter] does require FLTK 1.3 or later to implement its own user interface.
         ]

    There are numerous guest properties which can be used to further customize the login experience. For
    automatically logging in users, the same guest properties apply as for #userinput[pam_vbox]. See #myref(<autologon-unix>).

    In addition to the previously mentioned guest properties, #userinput[vbox-greeter] enables you to further customize its user interface.
    The following guest properties are located in the #filepath[/VirtualBox/GuestAdd/Greeter/] directory:

    - #codeph[HideRestart]: Set to 1 if #userinput[vbox-greeter] should hide the button to
                            restart the guest. This property must be set read-only for
                            the guest (#codeph[RDONLYGUEST]).

    - #codeph[HideShutdown]: Set to 1 if #userinput[vbox-greeter] should hide the button to
                             shutdown the guest. This property must be set read-only
                             for the guest (#codeph[RDONLYGUEST]).

    - #codeph[BannerPath]:   Path to a #filepath[.PNG] file to use as a banner image on
                             the top of the greeter. The image size must be 460 x 90
                             pixels, any bit depth. This property must be set read-only
                             for the guest (#codeph[RDONLYGUEST]).

    - #codeph[UseTheming]:   Set to 1 for turning on the following theming options. This property must be set
                             read-only for the guest (#codeph[RDONLYGUEST]).

    - #codeph[Theme/BackgroundColor]:             Hexadecimal RRGGBB color for the background. This property must be set
                                                  read-only for the guest (#codeph[RDONLYGUEST]).

    - #codeph[Theme/LogonDialog/HeaderColor]:     Hexadecimal RRGGBB foreground color for the header text.
                                                  This property must be set read-only for the guest (#codeph[RDONLYGUEST]).

    - #codeph[Theme/LogonDialog/BackgroundColor]: Hexadecimal RRGGBB color for the login dialog background.
                                                  This property must be set read-only for the guest (#codeph[RDONLYGUEST]).

    - #codeph[Theme/LogonDialog/ButtonColor]:     Hexadecimal RRGGBB background color for the login dialog
                                                  button. This property must be set read-only for the guest (#codeph[RDONLYGUEST]).

    #note[
        The same restrictions for the guest properties above apply as for the ones specified in the
        #codeph[pam_vbox] section.
         ]


== CPU Hot-Plugging

    With virtual machines running modern server operating systems, #product_name() supports CPU hot-plugging.

    On a physical computer CPU hot-plugging would mean that a CPU can be added or removed while the machine is
    running. #product_name() supports adding and removing of virtual CPUs while
    a virtual machine is running.

    CPU hot-plugging works only with guest operating systems that support the feature. So far this applies only to
    Linux and Windows Server. Windows supports only hot-add, while Linux supports hot-add and hot-remove. To use this
    feature with more than 8 CPUs, a 64-bit Linux guest is required.

    CPU hot-plugging is done using the #userinput[VBoxManage] command-line interface. First, hot-plugging
    needs to be enabled for a virtual machine:
    ```bash
VBoxManage modifyvm @VM-name --cpu-hotplug on
    ```

    The #codeph[-\-cpus] option is used to specify the maximum number of CPUs that the virtual machine can have:
    ```bash
VBoxManage modifyvm @VM-name --cpus 8
    ```

    When the VM is off, you can then add and remove virtual CPUs with the #userinput[VBoxManage modifyvm --plug-cpu]
    and #userinput[VBoxManage modifyvm --unplug-cpu] commands, which take the
    number of the virtual CPU as a parameter, as follows:
    ```bash
VBoxManage modifyvm @VM-name --plug-cpu 3
VBoxManage modifyvm @VM-name --unplug-cpu 3
    ```

    Note that CPU 0 can never be removed.

    While the VM is running, CPUs can be added and removed with the #userinput[VBoxManage controlvm plugcpu]
    and #userinput[VBoxManage controlvm unplugcpu] commands instead, as follows:
    ```bash
VBoxManage controlvm @VM-name plugcpu 3
VBoxManage controlvm @VM-name unplugcpu 3
    ```

    See #myref(<vboxmanage-modifyvm>) and #myref(<vboxmanage-controlvm>) for details.

    With Linux guests, the following applies:

    To prevent ejection while the CPU is still used it has to be ejected from within the guest before. The Linux
    Guest Additions contain a service which receives hot-remove events and ejects the CPU. Also, after a CPU is added
    to the VM it is not automatically used by Linux. The Linux Guest Additions service will take care of that if
    installed. If not a CPU can be started with the following command:
    ```bash
echo 1 > /sys/devices/system/cpu/cpu<id>/online
    ```


== Webcam Passthrough

=== Using a Host Webcam in the Guest

    #product_name() includes a feature called _webcam passthrough_, which
    enables a guest to use a host webcam. This complements the general USB passthrough support which was the typical
    way of using host webcams in legacy releases. The webcam passthrough support can handle non-USB video sources in
    theory, but this is completely untested.

    The host webcam can be attached to the VM using the #uicontrol[Devices] menu in the VM menu bar.
    The #uicontrol[Webcams] menu contains a list of available video input devices on the host. Clicking
    on a webcam name attaches or detaches the corresponding host device.

    The #userinput[VBoxManage] command line tool can be used to enable webcam passthrough. Please see the
    host-specific sections below for additional details. The following commands are available:

    - Get a list of host webcams, or other video input devices:
      ```bash
VBoxManage list webcams
      ```

      The output format is as follows:
      ```
alias "user friendly name" host path or identifier
      ```

      The alias can be used as a shortcut in other commands. Alias '.0' means the default video input device on the
      host. Alias '.1', '.2'means first, second video input device, and so on. The device order is host-specific.

    - Attach a webcam to a running VM, as follows:
      ```bash
VBoxManage controlvm @VM-name webcam attach [@host_path|@alias [@settings]]
      ```

      This attaches a USB webcam device to the guest.

      The #codeph[settings] parameter is a string #codeph[Setting1=Value1;Setting2=Value2], which
      enables you to configure the emulated webcam device. The following settings are supported:

      - #codeph[MaxFramerate]: The highest rate at
                which video frames are sent to the guest. A higher frame
                rate requires more CPU power. Therefore sometimes it is
                useful to set a lower limit. Default is no limit and
                allow the guest to use all frame rates supported by the
                host webcam.

      - #codeph[MaxPayloadTransferSize]: How many
                bytes the emulated webcam can send to the guest at a
                time. Default value is 3060 bytes, which is used by some
                webcams. Higher values can slightly reduce CPU load, if
                the guest is able to use larger buffers. However, a high
                <codeph>MaxPayloadTransferSize</codeph> might be not
                supported by some guests.

    - Detach a webcam from a running VM, as follows:
      ```bash
VBoxManage controlvm @VM-name webcam detach [@host_path|@alias]
      ```

    - List the webcams attached to a running VM, as follows:
      ```bash
VBoxManage controlvm @VM-name webcam list
      ```

      The output contains the path or alias which was used in the #userinput[webcam attach] command for
      each attached webcam.


=== Windows Hosts

    When the webcam device is detached from the host, the emulated webcam device is automatically detached from the guest.


=== macOS Hosts

    When the webcam device is detached from the host, the emulated webcam device remains attached to the guest and must be manually
    detached using the userinput[VBoxManage controlvm #varname[VM-name] webcam detach] command.


=== Linux and Oracle Solaris Hosts

    Host Webcam passthrough is restricted to 640x480 frames at 20 frames per second due to limitations in the Oracle Solaris V4L2 API.
    This may be addressed in a future Oracle Solaris release.

    When the webcam is detached from the host the emulated webcam device is automatically detached from the guest
    only if the webcam is streaming video. If the emulated webcam is inactive it should be manually detached using the
    #userinput[VBoxManage controlvm #varname[VM-name] webcam detach] command.

    Aliases #filepath[.0] and #filepath[.1] are mapped to #filepath[/dev/video0], alias
    #filepath[.2] is mapped to #filepath[/dev/video1] and so forth.


== Advanced Display Configuration

=== Custom VESA Resolutions

=== Configuring the Maximum Resolution of Guests When Using the Graphical Frontend



== Advanced Storage Configuration

=== Using the Raw Host Hard Disk from a Guest

==== Access the Entire Physical Hard Disk

==== Access to Individual Physical Hard Disk Partitions

=== Configuring the Hard Disk Vendor Product Data (VPD)

    #product_name() reports vendor product data for its virtual hard disks which consist of hard disk serial number,
    firmware revision and model number. These can be changed using the following commands:
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/SerialNumber" "serial"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/FirmwareRevision" "firmware"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/ModelNumber" "model"
    ```

    The serial number is a 20 byte alphanumeric string, the firmware revision an 8 byte alphanumeric string and the
    model number a 40 byte alphanumeric string. Instead of Port0, referring to the first port, specify the
    required SATA hard disk port.

    The above commands apply to virtual machines with an AHCI (SATA) controller. The commands for virtual machines
    with an IDE controller are:
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/piix3ide/0/Config/PrimaryMaster/SerialNumber" "serial"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/piix3ide/0/Config/PrimaryMaster/FirmwareRevision" "firmware"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/piix3ide/0/Config/PrimaryMaster/ModelNumber" "model"
    ```

    For hard disks, you can mark the drive as having a nonrotational medium by using the following command:
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/NonRotational" "1"
    ```

    Additional three parameters are needed for CD/DVD drives to report the vendor product data:
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/ATAPIVendorId" "vendor"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/ATAPIProductId" "product"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/ahci/0/Config/Port0/ATAPIRevision" "revision"
    ```

    The vendor id is an 8 byte alphanumeric string, the product id an 16 byte alphanumeric string and the revision a
    4 byte alphanumeric string. Instead of Port0, referring to the first port, specify the required SATA hard
    disk port.


== Fine Tuning the #product_name() NAT Engine


== Configuring the BIOS DMI Information

    The DMI data that #product_name() provides to guests can be changed for a specific VM.
    Use the following commands to configure the DMI BIOS information. In case your VM is configured to
    use EFI firmware you need to replace #codeph[pcbios] by #codeph[efi] in the keys.

    - DMI BIOS information (type 0)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVendor"        "BIOS Vendor"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVersion"       "BIOS Version"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSReleaseDate"   "BIOS Release Date"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSReleaseMajor"  1
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSReleaseMinor"  2
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSFirmwareMajor" 3
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSFirmwareMinor" 4
    ```

    - DMI system information (type 1)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVendor"      "System Vendor"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemProduct"     "System Product"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVersion"     "System Version"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemSerial"      "System Serial"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemSKU"         "System SKU"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemFamily"      "System Family"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiSystemUuid" \
    "9852bf98-b83c-49db-a8de-182c42c7226b"
    ```

    - DMI board information (type 2)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardVendor"       "Board Vendor"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardProduct"      "Board Product"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardVersion"      "Board Version"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardSerial"       "Board Serial"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardAssetTag"     "Board Tag"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardLocInChass"   "Board Location"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiBoardBoardType"    10
    ```

    - DMI system enclosure or chassis (type 3)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiChassisVendor"     "Chassis Vendor"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiChassisType"       3
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiChassisVersion"    "Chassis Version"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiChassisSerial"     "Chassis Serial"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiChassisAssetTag"   "Chassis Tag"
    ```

    - DMI processor information (type 4)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiProcManufacturer"  "GenuineIntel"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiProcVersion"       "Pentium(R) III"
    ```

    - DMI OEM strings (type 11)
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiOEMVBoxVer"        "vboxVer_1.2.3"
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/pcbios/0/Config/DmiOEMVBoxRev"        "vboxRev_12345"
    ```

    If a DMI string is not set, the default value of #product_name() is used.
    To set an empty string use "#codeph[\<EMPTY\>]".

    Note that in the above list, all quoted parameters (DmiBIOSVendor, DmiBIOSVersion but not DmiBIOSReleaseMajor)
    are expected to be strings. If such a string is a valid number, the parameter is treated as number and the VM will
    most probably refuse to start with an #codeph[VERR_CFGM_NOT_STRING] error. In that case, use \"#codeph[string:#varname[value]]\".
    For example:

    ```bash
    <pre xml:space="preserve">$ VBoxManage setextradata @VM-name \
"VBoxInternal/Devices/pcbios/0/Config/DmiSystemSerial"      "string:1234"
    ```

    Changing this information can be necessary to provide the DMI information of the host to the guest to prevent
    Windows from asking for a new product key. On Linux hosts, the DMI BIOS information can be obtained with the
    following command:
    ```bash
dmidecode -t0
    ```

    The DMI system information can be obtained as follows:
    ```bash
dmidecode -t1
    ```


== Configuring Custom ACPI Tables

    You can configure #product_name() to present up to four custom ACPI tables
    to the guest. Use a command such as the following to configure custom ACPI tables.
    Note that #codeph[CustomTable1], #codeph[CustomTable2], and #codeph[CustomTable3] are available in
    addition to #codeph[CustomTable0].
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/acpi/0/Config/CustomTable0" "/@path-to-table.bin"
    ```

    Configuring custom ACPI tables can for example avoid the need for asking for a new product key on Windows Vista,
    Windows 7, Windows 8 and later guests. On Linux hosts, one of the system's ACPI tables can be read from
    #filepath[/sys/firmware/acpi/tables/].


== Fine Tuning Timers and Time Synchronization

=== Configuring the Guest Time Stamp Counter (TSC) to Reflect Guest Execution

    By default, #product_name() keeps all sources of time visible to the guest synchronized to a single time source,
    the monotonic host time. This reflects the assumptions of many guest operating systems, which expect all time sources
    to reflect "wall clock" time. In special circumstances it may be useful however to make the time stamp counter (TSC)
    in the guest reflect the time actually spent executing the guest.

    This special TSC handling mode can be enabled on a per-VM basis, and for best results must be used only in
    combination with hardware virtualization. To enable this mode use the following command:
    ```bash
VBoxManage setextradata @VM-name "VBoxInternal/TM/TSCTiedToExecution" 1
    ```

    To revert to the default TSC handling mode use:
    ```bash
VBoxManage setextradata @VM-name "VBoxInternal/TM/TSCTiedToExecution"
    ```

    Note that if you use the special TSC handling mode with a guest operating system which is very strict about the
    consistency of time sources you may get a warning or error message about the timing inconsistency. It may also
    cause clocks to become unreliable with some guest operating systems depending on how they use the TSC.


=== Accelerate or Slow Down the Guest Clock

    For certain purposes it can be useful to accelerate or to slow down the virtual guest clock. This can be achieved as follows:
    ```bash
VBoxManage setextradata @VM-name "VBoxInternal/TM/WarpDrivePercentage" 200
    ```

    The above example will double the speed of the guest clock while
    ```bash
VBoxManage setextradata @VM-name@ "VBoxInternal/TM/WarpDrivePercentage" 50
    ```

    will halve the speed of the guest clock. Note that changing the rate of the virtual clock can confuse the guest
    and can even lead to abnormal guest behavior. For instance, a higher clock rate means shorter timeouts for virtual
    devices with the result that a slightly increased response time of a virtual device due to an increased host load
    can cause guest failures. Note further that any time synchronization mechanism will frequently try to
    resynchronize the guest clock with the reference clock, which is the host clock if the <#product_name()
    Guest Additions are active. Therefore any time synchronization should be disabled if the rate of the guest clock
    is changed as described above. See #myref(<changetimesync>).


=== Tuning the Guest additions Time Synchronization Parameters <changetimesync>

    The #product_name() Guest Additions ensure that the guest's system time is synchronized with the host time.
    There are several parameters which can be tuned. The parameters can be set for a specific VM using the following command:

    ```bash VBoxManage guestproperty set @VM-name "/VirtualBox/GuestAdd/VBoxService/@property" @value```

    #varname[property] is one of the following:
#table(
  columns: 2,
  stroke: none,
  [], [],

  [#codeph[-\-timesync-interval]],       [Specifies the interval at which to synchronize the time with the host. The default is 10000 ms (10 seconds)],
  [#codeph[-\-timesync-min-adjust]],     [The minimum absolute drift value measured in milliseconds to make adjustments for.
                                          The default is 1000 ms on OS/2 and 100 ms elsewhere.],
  [#codeph[-\-timesync-latency-factor]], [The factor to multiply the time query latency with to calculate the dynamic minimum adjust time. The
                                          default is 8 times, which means as follows:

                                          Measure the time it takes to determine the host time, the guest has to contact the VM host service which
                                          may take some time. Multiply this value by 8 and do an adjustment only if the time difference between host
                                          and guest is bigger than this value. Do not do any time adjustment otherwise.],
  [#codeph[-\-timesync-max-latency]],    [The max host timer query latency to accept. The default is 250 ms.],
  [#codeph[-\-timesync-set-threshold]],  [The absolute drift threshold, given as milliseconds where to start setting the time instead of trying to
                                          smoothly adjust it. The default is 20 minutes. ],
  [#codeph[-\-timesync-set-start]],      [Set the time when starting the time sync service.],
  [#codeph[-\-timesync-set-on-restore]], [Set the time after the VM was restored from a saved state when passing 1 as parameter. This is the default.
                                          Disable by passing 0. In the latter case, the time will be adjusted smoothly, which can take a long time.]
)

    All these parameters can be specified as command line parameters to #codeph[VBoxService] as well.


=== Disabling the Guest Additions Time Synchronization

    Once installed and started, the #product_name() Guest Additions will try to synchronize the guest time with the host time.
    This can be prevented by forbidding the guest service from reading the host clock:
    ```bash
VBoxManage setextradata @VM-name "VBoxInternal/Devices/VMMDev/0/Config/GetHostTimeDisabled" 1
    ```


== Installing the Alternate Bridged Networking Driver on Oracle Solaris 11 Hosts

== #product_name() VNIC Templates for VLANs on Oracle Solaris 11 Hosts



== Configuring Multiple Host-Only Network Interfaces on Oracle Solaris Hosts

    By default #product_name() provides you with one host-only network interface.
    Adding more host-only network interfaces on Oracle Solaris hosts requires manual configuration.
    Here is how to add another host-only network interface.

    Begin by stopping all running VMs. Then, unplumb the existing "vboxnet0" interface by execute the following command as root:
    ```bash
# ifconfig vboxnet0 unplumb
    ```

    If you have several vboxnet interfaces, you will need to unplumb all of them. Once all vboxnet interfaces are
    unplumbed, remove the driver by executing the following command as root:
    ```bash
# rem_drv vboxnet
    ```

    Edit the file #filepath[/platform/i86pc/kernel/drv/vboxnet.conf] and add a line for the new interface we want to add as shown below:
    ```bash
name="vboxnet" parent="pseudo" instance=1;
name="vboxnet" parent="pseudo" instance=2;
    ```

    Add as many of these lines as required with each line having a unique instance number.

    Next, reload the vboxnet driver by executing the following command as root:
    ```bash
# add_drv vboxnet
    ```

    On Oracle Solaris 11.1 and newer hosts you may want to rename the default vanity interface name. To check what name has been assigned, execute:
    ```bash
# dladm show-phys
LINK              MEDIA                STATE      SPEED  DUPLEX    DEVICE
net0              Ethernet             up         100    full      e1000g0
net2              Ethernet             up         1000   full      vboxnet1
net1              Ethernet             up         1000   full      vboxnet0]
    ```

    In the above example, we can rename "net2" to "vboxnet1" before proceeding to plumb the interface.
    This can be done by executing as root:

    ```bash
# dladm rename-link net2 vboxnet1
    ```

    Now plumb all the interfaces using #userinput[ifconfig vboxnet#varname[X] plumb], where
    #varname[X] would be 1 in this case. Once the interface is plumbed, it may be configured like any other
    network interface. Refer to the #userinput[ifconfig] documentation for further details.

    To make the settings for the newly added interfaces persistent across reboots, you will need to edit the files
    #filepath[/etc/inet/netmasks], and if you are using NWAM #filepath[/etc/nwam/llp] and add the appropriate entries
    to set the netmask and static IP for each of those interfaces. The #product_name() installer only updates these
    configuration files for the one "vboxnet0" interface it creates by default.


== Configuring #product_name() CoreDumper on Oracle Solaris Hosts

== #product_name() and Oracle Solaris Kernel Zones




== Locking Down #vbox_mgr()

=== Customizing #vbox_mgr()

=== VM Selector Customizations

=== Configure VM Selector Menu Entries

=== Configure VM Window Menu Entries

=== Configure VM Windows Status Bar Entries

=== Configure VM Window Visual Modes

=== Host Key Customization

=== Action when Terminating the VM

=== Default Action when Terminating the VM

=== Action for Handling a Guru Meditation

=== Configuring Automatic Mouse Capturing

=== Requesting Legacy Full-Screen Mode

=== Removing Certain Modes of Networking From the GUI



== Starting #product_name() Web Service Automatically

    The #product_name() web service, #userinput[vboxwebsrv], is used for controlling #product_name() remotely.
    It is documented in detail in the #product_name() Software Development Kit (SDK). See #myref(<VBoxAPI>).
    Web service start scripts are available for supported host operating systems.
    The following sections describe how to use the scripts. The #product_name() web service is never started
    automatically as a result of a standard installation.


=== Linux: Starting the Web Service With init <vboxwebsrv-linux>

    On Linux, the web service can be automatically started during host boot by adding appropriate parameters to the
    file #filepath[/etc/default/virtualbox]. There is one mandatory parameter, #codeph[VBOXWEB_USER], which must be
    set to the user which will later start the VMs. The parameters in the following table all start with the #codeph[VBOXWEB\_] prefix string.
    For example: #codeph[VBOXWEB_HOST] and #codeph[VBOXWEB_PORT].

#table(
    columns: 3,
    table.header([*Parameter*], [*Description*], [*Default*]),
    [#codeph[USER]],               [The user which the web service runs as],                       [],
    [#codeph[HOST]],               [The host to bind the web service to],                          [localhost],
    [#codeph[PORT]],               [The port to bind the web service to],                          [18083],
    [#codeph[SSL_KEYFILE]],        [Server key and certificate file, in PEM format],               [],
    [#codeph[SSL_PASSWORDFILE]],   [File name for password to server key],                         [],
    [#codeph[SSL_CACERT]],         [CA certificate file, in PEM format],                           [],
    [#codeph[SSL_CAPATH]],         [CA certificate path],                                          [],
    [#codeph[SSL_DHFILE]],         [DH file name or DH key length in bits],                        [],
    [#codeph[SSL_RANDFILE]],       [File containing seed for random number generator],             [],
    [#codeph[TIMEOUT]],            [Session timeout in seconds, 0 disables timeouts],              [300],
    [#codeph[CHECK_INTERVAL]],     [Frequency of timeout checks in seconds],                       [5],
    [#codeph[THREADS]],            [Maximum number of worker threads to run in parallel],          [100],
    [#codeph[KEEPALIVE]],          [Maximum number of requests before a socket will be closed],    [100],
    [#codeph[ROTATE]],             [Number of log files, 0 disables log rotation],                 [10],
    [#codeph[LOGSIZE]],            [Maximum log file size to trigger rotation, in bytes],          [1MB],
    [#codeph[LOGINTERVAL]],        [Maximum time interval to trigger log rotation, in seconds],    [1 day]
)

    Setting the parameter #codeph[SSL_KEYFILE] enables the SSL/TLS support. Using encryption is strongly
    encouraged, as otherwise everything, including passwords, is transferred in clear text.


=== Oracle Solaris: Starting the Web Sevice with SMF

    On Oracle Solaris hosts, the #product_name() web service daemon is integrated into the SMF framework.
    You can change the parameters, but do not have to if the defaults below already match your needs:
    ```bash
svccfg -s svc:/application/virtualbox/webservice:default setprop config/host=localhost
svccfg -s svc:/application/virtualbox/webservice:default setprop config/port=18083
svccfg -s svc:/application/virtualbox/webservice:default setprop config/user=root
    ```

    The table in #myref(<vboxwebsrv-linux>) showing the parameter names and defaults also
    applies for Oracle Solaris. The parameter names must be changed to lowercase and a prefix of
    #codeph[config/] has to be added. For example: #codeph[config/user] or #codeph[config/ssl_keyfile].
    If you make any change, do not forget to run the following command to put the changes into effect immediately:
    ```
svcadm refresh svc:/application/virtualbox/webservice:default
    ```

    If you forget the above command then the previous settings are used when enabling the service. Check the current
    property settings as follows:
    ```bash
svcprop -p config svc:/application/virtualbox/webservice:default
    ```

    When everything is configured correctly you can start the #product_name() web service with the following command:
    ```bash
svcadm enable svc:/application/virtualbox/webservice:default
    ```

    For more information about SMF, please refer to the Oracle Solaris documentation.


=== macOS: Starting the Web Service with launchd

    On macOS, launchd is used to start the #product_name() webservice. An example configuration file can be found in
    #filepath[\$HOME/Library/LaunchAgents/org.virtualbox.vboxwebsrv.plist]. It can be enabled by changing the
    #codeph[Disabled] key from #codeph[true] to #codeph[false]. To manually start the service use the following command:
    ```bash
launchctl load ~/Library/LaunchAgents/org.virtualbox.vboxwebsrv.plist
    ```

    For additional information on how launchd services could be configured see:
    #link("https://developer.apple.com/library/mac/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html").


== #product_name() Watchdog

    The memory ballooning service, formerly known as #userinput[VBoxBalloonCtrl], was renamed to
    VBoxWatchdog. This service now incorporates the following host services that are meant to be run in a server
    environment:
    - *Memory ballooning control.* This service automatically takes care of a VM's configured
       memory balloon. See #myref(<guestadd-balloon>). This service is useful for server environments
       where VMs may dynamically require more or less memory during runtime.

       The service periodically checks a VM's current memory balloon and its free guest RAM and automatically
       adjusts the current memory balloon by inflating or deflating it accordingly. This handling only applies to
       running VMs having recent Guest Additions installed.

    - *Host isolation detection.* This service provides a way to detect whether the host cannot reach the specific #product_name()
      server instance anymore and take appropriate actions, such as shutting down, saving the current state or even powering down certain VMs.

    All configuration values can be either specified using the command line or global extradata, whereas command line
    values always have a higher priority when set. Some of the configuration values also be specified on a per-VM
    basis. So the overall lookup order is: command line, per-VM basis extradata if available, global extradata.


=== Memory Ballooning Control

    The memory ballooning control inflates and deflates the memory balloon of VMs based on the VMs free memory and the requested maximum balloon size.

    To set up the memory ballooning control the maximum ballooning size a VM can reach needs to be set. This can be specified using the command line,
    as follows:
    ```bash
--balloon-max <Size in MB>
    ```

    Using a per-VM basis extradata value, as follows:
    ```bash
VBoxManage setextradata @VM-Name VBoxInternal2/Watchdog/BalloonCtrl/BalloonSizeMax <Size in MB>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/BalloonCtrl/BalloonSizeMax <Size in MB>
    ```

    #note[
      If no maximum ballooning size is specified by at least one of the parameters above, no ballooning will be
      performed at all.
         ]

    Setting the ballooning increment in MB can be either done using command line, as follows:
    ```bash
--balloon-inc <Size in MB>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/BalloonCtrl/BalloonIncrementMB <Size in MB>
    ```

    The default ballooning increment is 256 MB if not specified.

    The same options apply for a ballooning decrement. Using the command line, as follows:
    ```bash
--balloon-dec <Size in MB>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/BalloonCtrl/BalloonDecrementMB <Size in MB>
    ```

    The default ballooning decrement is 128 MB if not specified.

    The lower limit in MB for a balloon can be defined using the command line, as follows:
    ```bash
--balloon-lower-limit <Size in MB>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/BalloonCtrl/BalloonLowerLimitMB <Size in MB>
    ```

    The default lower limit is 128 MB if not specified.


=== Host Isolation Detection

    To detect whether a host is being isolated, that is, the host cannot reach the #product_name() server instance anymore,
    the host needs to set an alternating value to a global extradata value within a time period. If this value is not set
    within that time period a timeout occurred and the so-called host isolation response will be performed to the VMs handled.
    Which VMs are handled can be controlled by defining VM groups and assigning VMs to those groups. By default no groups are set,
    meaning that all VMs on the server will be handled when no host response is received within 30 seconds.

    Set the groups handled by the host isolation detection using the following command line:
    ```bash
--apimon-groups=<string[,stringN]>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/APIMonitor/Groups <string[,stringN]>
    ```

    Set the host isolation timeout using the following command line:
    ```bash
--apimon-isln-timeout=<ms>
    ```

    Using a global extradata value, as follows:
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/APIMonitor/IsolationTimeoutMS <ms>
    ```

    Set the actual host isolation response using the following command line:
    ```bash
--apimon-isln-response=<cmd>
    ```

    <p>Using a global extradata value, as follows: </p>
    ```bash
VBoxManage setextradata global VBoxInternal2/Watchdog/APIMonitor/IsolationResponse <cmd>
    ```

    The following response commands are available:
    - #codeph[none]. This has no effect.
    - #codeph[pause]. Pauses the execution of a VM.
    - #codeph[poweroff]. Shuts down the VM by pressing the virtual power button. The VM will not have the chance of
      saving any data or veto the shutdown process.
    - #codeph[save]. Saves the current machine state and then powers off the VM. If
      saving the machine state fails the VM will be paused.
    - #codeph[shutdown]. Shuts down the VM in a gentle way by sending an #codeph[ACPI] shutdown event to
      the VM's operating system. The OS then has the chance of doing a clean shutdown.


=== More Information

    For more advanced options and parameters like verbose logging check the built-in command line help accessible
    with #codeph[--help].


=== Linux: Starting the Watchdog Service With init <vboxwatchdog-linux>

    On Linux, the watchdog service can be automatically started during host boot by adding appropriate parameters to
    the file #filepath[/etc/default/virtualbox]. There is one mandatory parameter, #codeph[VBOXWATCHDOG_USER],
    which must be set to the user which will later start the VMs. For backward compatibility you can also specify
    #codeph[VBOXBALLOONCTRL_USER].

    The parameters in the following table all start with the #codeph[VBOXWATCHDOG\_] prefix string. For
    example: #codeph[VBOXWATCHDOG_BALLOON_INTERVAL] and #codeph[VBOXWATCHDOG_LOGSIZE]. Legacy
    parameters such as #codeph[VBOXBALLOONCTRL\_INTERVAL] can still be used.

#table(
    columns: 3,
    table.header([*Parameter*], [*Description*], [*Default*]),
    [#codeph[USER]],                 [The user which the web service runs as],                              [],
    [#codeph[ROTATE]],               [Number of log files, 0 disables log rotation],                        [10],
    [#codeph[LOGSIZE]],              [Maximum log file size to trigger rotation, in bytes],                 [1MB],
    [#codeph[LOGINTERVAL]],          [Maximum time interval to trigger log rotation, in seconds],           [1 day],
    [#codeph[BALLOON_INTERVAL]],     [Interval for checking the balloon size, in milliseconds],             [30000],
    [#codeph[BALLOON_INCREMENT]],    [Balloon size increment, in megabytes],                                [256],
    [#codeph[BALLOON_DECREMENT]],    [Balloon size decrement, in megabytes],                                [128],
    [#codeph[BALLOON_LOWERLIMIT]],   [Balloon size lower limit, in megabytes],                              [64],
    [#codeph[BALLOON_SAFETYMARGIN]], [Free memory required for decreasing the balloon size, in megabytes],  [1024],
    ) <table-vboxwatchdog-config-params>


=== Oracle Solaris: Starting the Watchdog Service with SMF

    On Oracle Solaris hosts, the #product_name() watchdog service daemon is integrated into
    the SMF framework. You can change the parameters, but do not have to if the defaults already match your needs:
    ```bash
svccfg -s svc:/application/virtualbox/balloonctrl:default setprop \
    config/balloon_interval=10000
svccfg -s svc:/application/virtualbox/balloonctrl:default setprop \
    config/balloon_safetymargin=134217728
    ```

    #myref(<table-vboxwatchdog-config-params>) also applies for Oracle Solaris. The parameter names must be changed to
    lowercase and a prefix of #codeph[config/] has to be added. For example: #codeph[config/user] or
    #codeph[config/balloon_safetymargin]. If you made any change, do not forget to run the following command to put the
    changes into effect immediately:
    ```bash
svcadm refresh svc:/application/virtualbox/balloonctrl:default
    ```

    If you forget the above command then the previous settings will be used when enabling the service. Check the
    current property settings with the following command:
    ```bash
svcprop -p config svc:/application/virtualbox/balloonctrl:default
    ```

    When everything is configured correctly you can start the #product_name() watchdog service with the following command:
    ```bash
svcadm enable svc:/application/virtualbox/balloonctrl:default
    ```

    For more information about SMF, please refer to the Oracle Solaris documentation.


== Other Extension Packs



== Starting Virtual Machines During System Boot

    You can start VMs automatically during system boot on Linux, Oracle Solaris, and macOS platforms for all users.


=== Linux: Starting the Autostart Service with init <autostart-linux>

    On Linux, the autostart service is activated by setting two variables in #filepath[/etc/default/virtualbox].
    The first one is #codeph[VBOXAUTOSTART_DB] which contains an absolute path to the autostart database directory.
    The directory should have write access for every user who should be able to start virtual machines automatically.
    Furthermore the directory should have the sticky bit set. The second variable is #codeph[VBOXAUTOSTART_CONFIG] which
    points the service to the autostart configuration file which is used during boot to determine whether to allow individual users to
    start a VM automatically and configure startup delays. The configuration file can be placed in #filepath[/etc/vbox] and contains
    several options. One is #codeph[default_policy] which controls whether the autostart service allows or denies to start a VM for users
    which are not in the exception list. The exception list starts with #codeph[exception_list] and contains a comma
    separated list with usernames. Furthermore a separate startup delay can be configured for every user to avoid overloading the host.
    A sample configuration is given below:
    ```
# Default policy is to deny starting a VM, the other option is "allow".
default_policy = deny

# Bob is allowed to start virtual machines but starting them
# will be delayed for 10 seconds
bob = {
    allow = true
    startup_delay = 10
}

# Alice is not allowed to start virtual machines, useful to exclude certain users
# if the default policy is set to allow.
alice = {
    allow = false
}
    ```

    Any user who wants to enable autostart for individual machines must set the path to the autostart database directory with the following command:
    ```bash
VBoxManage setproperty autostartdbpath @autostart-directory
    ```


=== Oracle Solaris: Starting the Autostart Service with SMF

    On Oracle Solaris hosts, the #product_name() autostart daemon is integrated into the SMF framework.
    To enable it you must point the service to an existing configuration file which has the same format as on Linux,
    see #myref(<autostart-linux>). For example:
    ```bash
svccfg -s svc:/application/virtualbox/autostart:default setprop \
    config/config=/etc/vbox/autostart.cfg
    ```

    When everything is configured correctly you can start the #product_name() autostart service with the following command:
    ```bash
svcadm enable svc:/application/virtualbox/autostart:default
    ```

    For more information about SMF, see the Oracle Solaris documentation.


=== macOS: Starting the Autostart Service with launchd

    On macOS, launchd is used to start the #product_name() autostart service. An example configuration file can be found in
    #filepath[/Applications/VirtualBox.app/Contents/MacOS/org.virtualbox.vboxautostart.plist]. To enable the service copy the
    file to #filepath[/Library/LaunchDaemons] and change the #codeph[Disabled] key from #codeph[true] to #codeph[false].
    Furthermore replace the second parameter to an existing configuration file which has the same format as on Linux, see #myref(<autostart-linux>).

    To manually start the service use the following command:
    ```bash
launchctl load /Library/LaunchDaemons/org.virtualbox.vboxautostart.plist
    ```

    For additional information on how launchd services can be configured see:
    #link("http://developer.apple.com/mac/library/documentation/MacOSX/Conceptual/BPSystemStartup/BPSystemStartup.html").


=== Windows: Starting the Autostart Service

    On Windows, autostart functionality consist of two components. The first component is a configuration file where
    the administrator can both set a delayed start for the VMs and temporarily disable autostarting for a particular
    user. The configuration file should be located in a folder accessible by all required users but it should have
    permissions allowing only reading by everyone but administrators. The configuration file contains several options.
    The #codeph[default_policy] controls whether the autostart service allows or denies starting of a VM for
    users that are not in the exception list. The exception list starts with #codeph[exception_list] and
    contains a comma separated list with usernames. Furthermore, a separate startup delay can be configured for every
    user to avoid overloading the host. A sample configuration is given below:
    ```
# Default policy is to deny starting a VM, the other option is "allow".
default_policy = deny

# Bob is allowed to start virtual machines but starting them
# will be delayed for 10 seconds
bob = {
    allow = true
    startup_delay = 10
}

# Alice is not allowed to start virtual machines, useful to exclude certain users
# if the default policy is set to allow.
alice = {
    allow = false
}
    ```

    The user name can be specified using the following forms: "user", "domain\\user", ".\\user" and "user\@domain". An
    administrator must add the #codeph[VBOXAUTOSTART_CONFIG] environment variable into system variables
    containing the path to the configuration file described above. The environment variable tells the autostart
    services which configuration file is used.

    The second component of autostart functionality is a Windows service. Every instance of this works on behalf of a
    particular user using their credentials.

    To enable autostarting for a particular user, a member of the administrators group must run the following
    command:
    ```bash
VBoxAutostartSvc install --user=@user [--password-file=@password-file]
    ```

    The password file should contain the password followed by a line break. The rest of the file is ignored. The user
    will be asked for a password if the password file is not specified.

    To disable autostarting for particular user, a member of the administrators group must run the following command:
    ```bash
VBoxAutostartSvc delete --user=@user
    ```

    If a user has changed their password then a member of the administrators group must either reinstall the service
    or change the service credentials using Windows Service Manager. Due to Windows security policies, the autostart
    service cannot be installed for users with empty passwords.

    Finally, the user should define which VMs should be started at boot. The user should run the following command
    for every VM they want to start at boot:
    ```bash
VBoxManage modifyvm @VM name or UUID --autostart-enabled on
    ```

    The user can remove a particular VM from the VMs starting at boot by running the following command:
    ```bash
VBoxManage modifyvm @VM name or UUID --autostart-enabled off
    ```

    #note[
        On Windows hosts, starting VMs by using the autostart service might cause some issues, as the virtual machines
        are starting within the same session as VBoxSVC. For more information see #myref(<vboxsvc-session-0>).
         ]


== Encryption of VMs

    #product_name() enables you to transparently encrypt the VM data stored in the configuration file, saved state,
    and EFI boot data for the guest.

    #product_name() uses the AES algorithm in various modes. The selected mode depends on the encrypting component of the VM.
    #product_name() supports 128-bit or 256-bit data encryption keys (DEK). The DEK is stored encrypted in the VM configuration
    file and is decrypted during VM startup.

    Since the DEK is stored as part of the VM configuration file, it is important that the file is kept safe. Losing
    the DEK means that the data stored in the VM is lost irrecoverably. Having complete and up-to-date backups of all
    data related to the VM is the responsibility of the user.

    The VM, even if it is encrypted, may contain media encrypted with different passwords. To deal with this, the
    password for the VM has a password identifier, in the same way as passwords for media. The password ID is an
    arbitrary string which uniquely identifies the password in the VM and its media. You can use the same password and
    ID for both the VM and its media. </p>


=== Limitations of VM Encryption

    There are some limitations the user needs to be aware of when using this feature:

    - Exporting appliances containing an encrypted VM is not possible, because the OVF specification does not
      support this. The VM is therefore decrypted during export.

    - The DEK is kept in memory while the VM is running to be able to encrypt and decrypt VM data. While this
      should be obvious the user needs to be aware of this because an attacker might be able to extract the key on a
      compromised host and decrypt the data.

    - When encrypting or decrypting the VM, the password is passed in clear text using the #product_name() API.
      This needs to be kept in mind, especially when using third party API clients which make use of the web service
      where the password might be transmitted over the network. The use of HTTPS is mandatory in such a case.


=== Encrypting a VM

    To encrypt an unencrypted VM with #userinput[VBoxManage], use:
    ```bash
VBoxManage encryptvm @uuid|@VM-name setencryption --new-password @filename|- \
    --cipher @cipher-ID --new-password-id @ID
    ```

    To supply the encryption password, point #userinput[VBoxManage] to the file where the password is stored or
    specify #codeph[-] to let #userinput[VBoxManage] prompt for the password on the command line.

    The cipher parameter specifies the cipher to use for encryption and can be either #codeph[AES-128] or
    #codeph[AES-256]. The appropriate mode of operation, such as GCM, CTR, or XTS will be selected by the VM
    depending on the encrypting component. The specified password identifier can be freely chosen by the user and is
    used for correct identification when supplying multiple passwords for the VM.


=== Opening an Encrypted VM

    When #product_name() has just started up the encrypted VM cannot be opened and it stays inaccessible.
    Also, the encrypted VM stays inaccessible if it was just registered without a password or the password is incorrect.
    The user needs to provide the password using #vbox_mgr() or with the following #userinput[VBoxManage] command:
    ```bash
VBoxManage encryptvm @uuid|@VM-name addpassword --password @filename|- --password-id @ID
    ```

    To supply the encryption password point #userinput[VBoxManage] to the file where the password is
    stored or specify #codeph[-] to let #userinput[VBoxManage] prompt for the password on the
    command line.

    If #varname[ID] is the same as the password identifier supplied when encrypting the VM it updates the accessibility state.

    To remove the entered password from the VM memory, use #userinput[VBoxManage] as follows:
    ```bash
VBoxManage encryptvm @uuid|@VM-name removepassword @ID
    ```

    If #varname[ID] is the same as the password identifier supplied when encrypting the VM it updates the
    accessibility state.

    #note[
         If a machine becomes inaccessible all passwords are purged. You have to add required passwords again,
         using the #userinput[VBoxManage encryptvm #varname[VM-name] addpassword] command.
         ]


=== Decrypting Encrypted VMs

    In some circumstances it might be required to decrypt previously encrypted VMs. This can be done using
    #userinput[VBoxManage] with the following command:
    ```bash
VBoxManage encryptvm @uuid|@VM-name setencryption --old-password @file|-
    ```

    The only required parameter is the password the VM was encrypted with. The options are the same as for encrypting VMs.


== #product_name() Expert Storage Management

    In case the snapshot model of #product_name() is not sufficient it is
    possible to enable a special mode which makes it possible to reconfigure storage attachments while the VM is
    paused. The user has to make sure that the disk data stays consistent to the guest because unlike with hotplugging
    the guest is not informed about detached or newly attached media.

    The expert storage management mode can be enabled per VM executing:
    ```bash
VBoxManage setextradata @VM-name "VBoxInternal2/SilentReconfigureWhilePaused" 1
    ```

    You can reconfigure storage attachments later while the VM is paused by using the #userinput[VBoxManage storageattach] command.


== Handling of Host Power Management Events

== Passing Through SSE4.1/SSE4.2 Instructions

== Support for Keyboard Indicator Synchronization

== Capturing USB Traffic for Selected Devices

    You can capture USB traffic for single USB devices or on the root hub level, which captures the traffic of all
    USB devices attached to the root hub. #product_name() stores the traffic in
    a format which is compatible with Wireshark. To capture the traffic of a specific USB device it must be attached
    to the VM with #userinput[VBoxManage] using the following command:
    ```bash
VBoxManage controlvm @VM-name usbattach @device uuid|@address --capturefile @filename
    ```

    In order to enable capturing on the root hub use the following command while the VM is not running:
    ```bash
VBoxManage setextradata @VM-name \
    "VBoxInternal/Devices/usb-ehci/0/LUN#0/Config/CaptureFilename" @filename
    ```

    The command above enables capturing on the root hub attached to the EHCI controller. To enable it for the OHCI or
    XHCI controller replace #codeph[usb-ehci] with #codeph[usb-ohci] or #codeph[usb-xhci], respectively.


== Configuring the Heartbeat Service



== Encryption of Disk Images <diskencryption>

    #product_name() enables you to transparently encrypt the data stored in hard disk images for the guest.
    It does not depend on a specific image format to be used. Images which have the data encrypted are not
    portable between #product_name() and other virtualization software.

    #product_name() uses the AES algorithm in XTS mode and supports 128-bit or 256-bit data encryption keys (DEK).
    The DEK is stored encrypted in the medium properties and is decrypted during VM startup by entering a password which
    was chosen when the image was encrypted.

    Since the DEK is stored as part of the VM configuration file, it is important that it is kept safe. Losing the
    DEK means that the data stored in the disk images is lost irrecoverably. Having complete and up-to-date backups of
    all data related to the VM is the responsibility of the user.


=== Limitations of Disk Encryption

    There are some limitations the user needs to be aware of when using this feature:

        - Since encryption works only on the stored user data, it is currently not possible to check for metadata
          integrity of the disk image. Attackers might destroy data by removing or changing blocks of data in the image
          or change metadata items such as the disk size.

        - Exporting appliances which contain encrypted disk images is not possible because the OVF specification does
          not support this. All images are therefore decrypted during export.

        - The DEK is kept in memory while the VM is running to be able to decrypt data read and encrypt data written by
          the guest. While this should be obvious the user needs to be aware of this because an attacker might be able
          to extract the key on a compromised host and decrypt the data.

        - When encrypting or decrypting the images, the password is passed in clear text using the #product_name() API.
          This needs to be kept in mind, especially when using third party API clients which make use of the webservice
          where the password might be transmitted over the network. The use of HTTPS is mandatory in such a case.

        - Encrypting images with differencing images is only possible if there are no snapshots or a linear chain of
          snapshots. This limitation may be addressed in a future #product_name() version.

        - The disk encryption feature can protect the content of the disks configured for a VM only. It does not cover
          any other data related to a VM, including saved state or the configuration file itself.


=== Encrypting Disk Images

    Encrypting disk images can be done either using #vbox_mgr() or the #userinput[VBoxManage]. While #vbox_mgr() is easier to use,
    it works on a per VM basis and encrypts all disk images attached to the specific VM. With #userinput[VBoxManage] one can encrypt
    individual images, including all differencing images. To encrypt an unencrypted medium with #userinput[VBoxManage], use:
    ```bash
VBoxManage encryptmedium @uuid|@filename \
    --newpassword @filename|- --cipher @cipher-ID --newpasswordid @ID
    ```

    To supply the encryption password point #userinput[VBoxManage] to the file where the password is
    stored or specify #codeph[-] to let #userinput[VBoxManage] ask you for the password on the
    command line.

    The cipher parameter specifies the cipher to use for encryption and can be either
    #codeph[AES-XTS128-PLAIN64] or #codeph[AES-XTS256-PLAIN64]. The specified password identifier
    can be freely chosen by the user and is used for correct identification when supplying multiple passwords during
    VM startup.

    If the user uses the same password when encrypting multiple images and also the same password identifier, the
    user needs to supply the password only once during VM startup.


=== Starting a VM with Encrypted Images

    When a VM is started using #vbox_mgr(), a dialog will open where the user
    needs to enter all passwords for all encrypted images attached to the VM. If another frontend like VBoxHeadless is
    used, the VM will be paused as soon as the guest tries to access an encrypted disk. The user needs to provide the
    passwords through <userinput>VBoxManage</userinput> using the following command:
    ```bash
VBoxManage controlvm @uuid|@VM-name addencpassword @ID @password [--removeonsuspend yes|no]
    ```

    #varname[ID] must be the same as the password identifier supplied when encrypting the images.
    #varname[password] is the password used when encrypting the images. Optionally, you can specify
    #codeph[-\-removeonsuspend] yes|no to specify whether to remove the password from VM memory when the VM is suspended.
    Before the VM can be resumed, the user needs to supply the passwords again. This is useful when a VM is suspended by a host
    suspend event and the user does not want the password to remain in memory.


=== Decrypting Encrypted Images

    In some circumstances it might be required to decrypt previously encrypted images. This can be done in #vbox_mgr()
    for a complete VM or using #userinput[VBoxManage] with the following command:
    ```bash
VBoxManage encryptmedium @uuid|@filename --oldpassword @file|-
    ```

    The only required parameter is the password the image was encrypted with. The options are the same as for
    encrypting images.


== Paravirtualized Debugging

=== Hyper-V Debug Options

==== Setting up Windows Guests for Debugging with the Hyper-V Paravirtualization Provider



== Accessing USB devices Exposed Over the Network with USB/IP

    #product_name() supports passing through USB devices which are exposed over the network using the USB over IP protocol
    without the need to configure the client side provided by the kernel and usbip tools. Furthermore, this feature works with #product_name()
    running on any supported host, rather than just Linux alone, as is the case with the official client.

    To enable support for passing through USB/IP devices, use the following command to add the device server that exports the devices:
    ```bash
VBoxManage usbdevsource add @unique-name --backend USBIP --address @device-server[:@port]
    ```

    USB devices exported on the device server are then accessible through #vbox_mgr() or #userinput[VBoxManage], like any USB devices
    attached locally. This can be used multiple times to access different device servers.

    To remove a device server, the following command can be used:
    ```bash
VBoxManage usbdevsource remove @unique-name
    ```


=== Setting up USB/IP Support on a Linux System

    This section gives a brief overview on how to set up a Linux based system to act as a USB device server. The
    system on the server requires that the #filepath[usbip-core.ko] and #filepath[usbip-host.ko]
    kernel drivers are available, and that the USB/IP tools package is installed. The particular installation method
    for the necessary tools depends on which distribution is used. For example, for Debian based systems, use the
    following command to install the required tools:
    ```bash
apt-get install usbip-utils
    ```

    To check whether the necessary tools are already installed use the following command:
    ```bash
usbip list -l
    ```

    This should produce output similar to that shown in the example below:
    ```
 - busid 4-2 (0bda:0301)
   Realtek Semiconductor Corp. : multicard reader (0bda:0301)

 - busid 5-1 (046d:c52b)
   Logitech, Inc. : Unifying Receiver (046d:c52b)
    ```

    If everything is installed, the USB/IP server needs to be started as #codeph[root] using the following command:
    ```bash
usbipd -D
    ```

    See the documentation for the installed distribution to determine how to start the service when the system boots.

    By default, no device on the server is exported. This must be done manually for each device. To export a device
    use the following command:
    ```bash
usbip bind -b "bus identifier"
    ```

    To export the multicard reader in the previous example:
    ```bash
usbip bind -b 4-2
    ```


=== Security Considerations

    The communication between the server and client is unencrypted and there is no authorization required to access
    exported devices. An attacker might sniff sensitive data or gain control over a device. To mitigate this risk, the
    device should be exposed over a local network to which only trusted clients have access. To access the device
    remotely over a public network, a VPN solution should be used to provide the required level of security
    protection.


== Using Hyper-V with #product_name()

== Nested Virtualization

== VBoxSVC running in Windows Session 0 <vboxsvc-session-0>

== VISO file format / RTIsoMaker
