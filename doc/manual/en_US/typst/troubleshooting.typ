#import "global.typ" : *

= Troubleshooting

Understand how to find VirtualBox files and processes, how to collect debugging information,
and identify and address common issues that can occur while working with #product_name().

== Where #product_name() Stores its Files

=== The VM Folder

=== Global Settings

=== Summary of Configuration Data Locations

=== #product_name() XML Files



== #product_name() Host Processes

== #product_name() Guest Processes

== Categorizing and Isolating Problems



== Collecting Debugging Information

    For problem determination, it is often important to collect debugging information which can be analyzed by #product_name() support.
    This section contains information about what kind of information can be obtained.

    Every time #product_name() starts up a VM, a so-called _release log file_ is created, containing lots of information about the VM configuration and runtime events.
    The log file is called #filepath[VBox.log] and resides in the VM log file folder, which is #filepath[\$HOME/VirtualBox VMs/#varname[VM-name]/Logs] by default.

    When starting a VM, the configuration file of the last run will be renamed to #filepath[.1], up to #filepath[.3]. Sometimes when there is a problem,
    it is useful to have a look at the logs. You are also required to supply the corresponding log file when requesting support for #product_name().

    For convenience, for each virtual machine, #vbox_mgr() can show these logs in a window. Select a virtual machine from the machine list on the left and click
    #uicontrol[Logs] in the machine tools menu.

    The release log file, #filepath[VBox.log], contains a wealth of diagnostic information, such as Host OS type and version, #product_name() version and build.
    It also includes a complete dump of the guest's configuration (CFGM), detailed information about the host CPU type and supported features, whether hardware
    virtualization is enabled, information about VT-x/AMD-V setup, state transitions (such as creating, running, paused, stopping), guest BIOS messages,
    Guest Additions messages, device-specific log entries and, at the end of execution, final guest state and condensed statistics.

    In case of crashes, it is very important to collect _crash dumps_. This is true for both host and guest crashes. For information about enabling core dumps
    on Linux, Oracle Solaris, and macOS systems, refer to the following core dump article on the #product_name() website:
    #link("http://www.virtualbox.org/wiki/Core_dump").

    You can also use #userinput[VBoxManage debugvm] to create a dump of a complete virtual machine. See #myref(<vboxmanage-debugvm>).

    For network related problems, it is often helpful to capture a trace of network traffic. If the traffic is routed through an adapter on the host,
    it is possible to use Wireshark or a similar tool to capture the traffic there. However, this often also includes a lot of traffic unrelated to the VM.

    #product_name() provides an ability to capture network traffic only on a specific VM's network adapter. Refer to the following network tracing article
    on the #product_name() website for information on enabling this capture:
    #link("http://www.virtualbox.org/wiki/Network_tips").

    The trace files created by #product_name() are in #filepath[.pcap] format and can be easily analyzed with Wireshark.


=== Using the VBoxBugReport Command to Collect Debug Information Automatically

=== The Built-in VM Debugger

=== VM Core Format



== Running Legacy Guest OSs

=== Graphics and Mouse Integration

    In older Linux and Oracle Solaris guests, #product_name() graphics and mouse integration goes through the X Window System.
    #product_name() can use the X.Org variant of the system, or XFree86 version 4.3 which is identical to the first X.Org release.
    During the installation process, the X.Org display server will be set up to use the graphics and mouse drivers that come with the Guest Additions.

    After installing the Guest Additions into a fresh installation of most Linux distributions or Oracle Solaris systems,
    the guest's graphics mode will change to fit the size of the #product_name() window on the host when it is resized.
    You can also ask the guest system to switch to a particular resolution by sending a video mode hint using the #userinput[VBoxManage] tool.

    Multiple guest monitors are supported in guests using the X.Org server version 1.3, which is part of release 7.3 of the X Window System version 11,
    or a later version. The layout of the guest screens can be adjusted as needed using the tools which come with the guest operating system.

    The #product_name() Guest Additions includes drivers for X.Org. You should not need to change these.
    By default these drivers are in the following directory:
    #filepath[/opt/VBoxGuestAdditions-#varname[version]/other/]

    The correct versions for the X server are symbolically linked into the X.Org driver directories.

    For graphics integration to work correctly, the X server must load the #codeph[vboxvideo] driver.
    Many recent X server versions look for it automatically if they see that they are running in #product_name().
    For an optimal user experience, the guest kernel drivers must be loaded and the Guest Additions tool #userinput[VBoxClient]
    must be running as a client in the X session.

    For mouse integration to work correctly, the guest kernel drivers must be loaded. In addition, for legacy X servers
    the correct #codeph[vboxmouse] driver must be loaded and associated with #filepath[/dev/mouse] or #filepath[/dev/psaux].
    For most guests, a driver for a PS/2 mouse must be loaded and the correct vboxmouse driver must be associated with #filepath[/dev/vboxguest].

    The #product_name() guest graphics driver can use any graphics configuration for which the virtual resolution fits into the virtual
    video memory allocated to the virtual machine, minus a small amount used by the guest driver, as described in #ref(<settings-display>, supplement: "Display Settings", form: "normal").
    The driver will offer a range of standard modes at least up to the default guest resolution for all active guest monitors.
    The default mode can be changed by setting the output property VBOX_MODE to "\<width\>x\<height\>" for any guest monitor. When VBoxClient and the kernel
    drivers are active this is done automatically when the host requests a mode change. The driver for older versions can only receive new modes by querying the host
    for requests at regular intervals.

    With legacy X Servers before version 1.3, you can also add your own modes to the X server configuration file.
    Add them to the "Modes" list in the "Display" subsection of the "Screen" section. For example, the following section has a custom 2048x800 resolution mode added:
    ```
Section "Screen"
    Identifier    "Default Screen"
    Device        "VirtualBox graphics card"
    Monitor       "Generic Monitor"
    DefaultDepth  24
    SubSection "Display"
            Depth         24
            Modes         "2048x800" "800x600" "640x480"
    EndSubSection
EndSection
    ```


=== Guest OSs With no ATAPI CD-ROM Support May Fail to Boot

=== Windows 2000 Installation Failures

=== Windows 3.x Limited to 64MB RAM

=== No Networking in Windows Vista Guests

=== No USB 3.0 Support in Windows 7 Guests

=== Windows Fails After Changing the VM Configuration

=== IDE/SATA Errors on Guest OSs

=== Buggy Linux 2.6 Kernel Versions

=== Crash on Start Caused by Kernel Bugs

=== Linux Guests May Caus a High CPU load

=== Certain Oracle Solaris 10 Releases May Take a Long Time to Boot with SMP

=== Older Solaris Releases Do Not Work with E1000 Ethernet



== Known Issues

=== General Issues

==== Responding to Guest IDE/SATA Flush Requests

==== Performance Variation with Frequency Boosting

==== Frequency Scaling Effect on CPU Usage

==== Inaccurate Windows CPU Usage Reporting

==== Poor Performance Caused by Host Power Management

==== Guest SMP (Multiprocessor) Limitations

==== Can't Compact VMDK Virtual Disk Images

==== Preserving the Aspect Ratio in Scale Mode Not Available on All Hosts

==== Drag Limitations

==== Guest OS Won't Run Using ICH9


=== Windows Guests

==== How to Record Bluescreen Information from Windows Guests

==== Windows Guests Cause a High CPU Load

==== Long Delays When Accessing Shared Folders

==== USB Tablet Coordinates Wrong in Windows 98 Guests

==== Windows Guests are Removed From an Active Directory Domain After Restoring a Snapshot

==== Windows XP Guests Have Slower Transmission Rates


=== Linux Guests

==== Repeated Rebuild of Kernel Modules on Reboot of Guest

==== Error When Removing a Monitor


=== Guest Control Not Working


=== Arm Guests

====  Saved States and Snapshots Not Usable in <&product-version&>



=== Windows Hosts

==== CD and DVD Changes Not Recognized

==== Issues Accessing Network Shares When VBoxSVC running in Windows Session 0

==== Sluggish Response When Using Microsoft RDP Client

==== Running an iSCSI Initiator and Target on a Single System

==== Bridged Networking Adapters Missing

==== Host-Only Networking Adapters Cannot be Created

==== Poor performance when using #product_name() and Hyper-V on the same host


=== Linux Hosts

==== Repeated Rebuild of Kernel Modules on Reboot of Host

==== Linux Kernel Module Refuses to Load

==== Linux Host CD/DVD or Floppy Disk Drive not Found

==== Strange Guest IDE Error Messages When Writing to CD or DVD

==== VBoxSVC IPC Issues

==== USB Not Working

==== PAX/grsec Kernels

==== Linux Kernel vmalloc Pool Exhausted


=== Oracle Solaris Hosts

==== Cannot Start VM, Not Enough Contiguous Memory

=== macOS Hosts

==== Internal Networking Not Working

==== macOS Host Limitations

