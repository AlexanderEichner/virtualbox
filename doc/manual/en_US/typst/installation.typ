#import "global.typ" : *

= Installing #product_name() <installation>

== Choosing an Installation package <choose-inst-pkg>

=== Intel Host CPU Requirements

=== Arm Host Limitations

    The following limitations apply when using an Arm platform host:
    - Virtual machines must use an Arm-based guest operating system. Running an x86-based guest operating  system on an Arm host platform is not supported.
    - Only VMSVGA is supported as a graphics controller.
    - Unattended installation isn't available.
    - The following *System* page settings aren't available for Arm guests:
        - *Motherboard tab:* Chipset, TPM
        - *Processor tab:* Extended Features such as Enable PAE/NX, Enable Nested VT-x/AMD-V

== Installing on Windows Hosts <installation-windows>

=== Prerequisites

=== Windows Installation Directory Security Requirements

=== Performing the Installation

=== Uninstallation

=== Unattended Installation

=== Public Properties



== Installing on macOS Hosts

=== Performing the Installation

=== Uninstallation

=== Unattended Installation



== Installing on Linux Hosts

=== Prerequisites

=== The #product_name() Kernel Modules <external-kernel-modules>

==== Kernel Modules and UEFI Secure Boot

=== Performing the Installation

==== Installing #product_name() from a Debian or Ubuntu Package

==== Using the Alternative Generic Installer (#product_name()\.run)

==== Performing a Manual Installation

==== Updating and Uninstalling #product_name()

==== Automatic Installation of Debian Packages

==== Automatic Installation of RPM Packages

==== Automatic Installation Options <linux-install-opts>


=== The vboxusers Group

=== Starting #product_name() on Linux



== Installing on Oracle Solaris Hosts

=== Performing the Installation

=== The vboxuser Group

=== Starting #product_name() on Oracle Solaris

=== Uninstallation

=== Unattended Installation

=== Configuring a Non-Global Zone for Running #product_name()

== Starting #product_name()

