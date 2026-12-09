#import "global.typ" : *
#import "@preview/calloutly:1.2.1" : note

= Virtual Networking

== Configure Networking

    Use the #uicontrol[Network] tool in #vbox_mgr() to create and manage the networks used by #product_name() VMs to communicate each other,
    the host machine, and external resources.

    #note[You also need to enable the virtual networks to use with each VM you create. See #myref(<settings-network>).]

    The network types available are:

    - #uicontrol[Host-only]. A network for VMs to communicate internally on this machine, but not with external networks.
    - #uicontrol[NAT]. The default network used by VirtualBox, suitable for most communication between VMs and external networks.
    - #uicontrol[Cloud]. A network used to connect to Oracle Cloud Infrastructure.


=== Create a Network

=== Remove a Network

=== Edit a Network


== Virtual Networking Hardware

== Introduction of Networking Modes

== Network Address Translation (NAT) <network-nat>

=== Configuring Port Forwarding with NAT

=== PXE Booting with NAT

=== NAT Limitations



== #product_name() NAT Network Service



== Fine Tuning the #product_name() NAT Engine

=== Configuring the Address of a NAT Network Interface

=== Configuring the Boot Server (Next Server) of a NAT Network Interface

=== Enabling DNS Proxy in NAT Mode

=== Using the Host's Resolver as a DNS Proxy in NAT Mode

==== User-Defined Host Name Resolving


=== Configuring the Aliasing of the NAT Engine

== Bridged Networking <network-bridged>

== Internal Networking <network-internal>

== Host-Only Networking <network-hostonly>

== UDP Tunnel Networking

== VDE Networking

== Cloud Networking

== Limiting Bandwidth for Network Input/Output

== Improving Network Performance

