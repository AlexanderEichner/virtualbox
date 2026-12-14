#import "global.typ" : *
#import "@preview/calloutly:1.2.1" : caution

= About #product_name() <about>

#product_name() is a cross-platform virtualization application. That means it extends the
capabilities of your existing computer so that it can run multiple operating systems, inside
multiple virtual machines (VMs), at the same time. As an example, you can run Windows and
Linux on your Mac, run Windows Server on your Linux server, run Linux on your Windows PC,
and so on, all alongside your existing applications.

You can install and run as many virtual machines as you like. The only practical limits are disk
space and memory. You can also save, copy, export and transfer VMs between hosts.

#product_name() can run on multiple host operating systems, and on small embedded systems or
desktop machines all the way up to data center servers and Cloud environments. You can install
appliances (VMs pre-installed with applications and configured for a particular purpose, such as a
mail server) to save time and improve consistency. You may even be able to install an old OS that
your host computer no longer runs, because you can configure virtual hardware in a VM to suit
your needs.

Virtualization can significantly reduce hardware and electricity costs. Most of the time, computers
only use a fraction of their potential power and run with low average system loads. A lot of
hardware resources are therefore wasted. So, instead of running many such physical computers
that are only partially used, you can pack many VMs onto a few powerful hosts and balance the
loads between them.

#product_name() is a useful tool for development and testing. For example, you can investigate
issues with software configuration or networking using VMs

== #product_name() Components

#figure(
  image("images/components.png", width: 80%),
  caption: [Architecture of #product_name()],
) <components>


#product_name() is installed on the _host operating system_. The _host_ is the physical computer,
such as a laptop or server, where you run #product_name() and the virtual machines you create or
import. There are versions of #product_name() for Windows, macOS, Linux, and Oracle Solaris
hosts. See #myref(<choose-inst-pkg>) for more information. The
#product_name() Package consists is licensed under the GNU General Public License V3.

The _guest operating system (guest OS)_ is the OS that is running inside a virtual machine.
Theoretically, #product_name() can run any x86 OS such as DOS, Windows, OS/2, FreeBSD,
and OpenBSD on an x86_64 host. It can also run a selection of Arm guests on Arm hosts. See #myref(<guest-systems>)

The _virtual machine (VM)_ is the special environment that #product_name() creates for your
guest OS while it is running. In other words, you run your guest OS in a VM. Normally, a VM is
shown as a window on your computer's desktop. Depending on which of the various frontends of
#product_name() you use, the VM might be shown in full screen mode or remotely on another
computer.

Internally, #product_name() treats a VM as a set of parameters that specify its behavior. Some
parameters describe hardware settings, such as the amount of memory and number of CPUs
assigned. Other parameters describe the state information, such as whether the VM is running or
saved.

You can view these VM settings in #vbox_mgr(), in the Settings window, and by running
the `VBoxManage` command. See #myref(<vboxmanage>).

_Guest Additions_ for OSs that qualify for Oracle Premier Support are included in the #product_name()
base package. These are installed _inside_ a VM, once the OS is installed and running, to improve
performance of the guest OS and to add extra features. See #myref(<guest-additions>)

== #product_name() Features

#caution[Do not run other hypervisors together with #product_name()

While several hypervisors can normally be _installed_ in parallel, do not attempt to run virtual
machines from competing hypervisors at the same time. #product_name() cannot track what
another hypervisor is currently attempting to do on the same host, and especially if several
products attempt to use hardware virtualization features such as VT-x, this can crash the entire
host.
]

== Guest Operating Systems <guest-systems>

You can run most operating systems (OSs) successfully on a virtual machine (VM) in #product_name().

However, to achieve near-native performance of the guest code on your machine, some
optimizations that are specific to certain OSs had to be made.

Other guest OSs can be used with #product_name(), but only qualify for limited support.

The virtual hardware determines the choice of guest OSs available, as does the host machine.
Ensure you take all aspects of VM configuration into consideration when creating a VM.

=== Host and Guest Combinations <host-guest-matrix>

=== Guest OSs That Run on x86_64 Hosts

=== Guest OSs That Run on Arm64 Hosts

=== 64-bit Guests

