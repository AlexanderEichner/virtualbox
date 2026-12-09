#import "global.typ" : *

#show raw.where(lang: "bash"): r => {
  show "@VM-name":             it => varname(it.text.slice(1))
  r
}

= Remote Virtual Machines <remotevm>

== Remote Display (VRDP Support)

    #product_name() can display virtual machines remotely, meaning that a virtual machine can execute on one computer
    even though the machine will be displayed on a second computer, and the machine will be controlled from there as well,
    as if the virtual machine was running on that second computer.

    For maximum flexibility, #product_name() implements remote machine display through a generic extension interface called
    the VirtualBox Remote Desktop Extension (VRDE). The base open source #product_name() package provides this interface,
    while implementations can be supplied by third parties with #product_name() extension packages, which must be installed separately from the base package.
    See #myref(<install-ext-pack>).

    #product_name() provides support for the VirtualBox Remote Display Protocol (VRDP) in the base package.

    VRDP is a backward-compatible extension to Microsoft's Remote Desktop Protocol (RDP). As a result, you can use any standard RDP client to control the remote VM.

    Even when the extension is installed, the VRDP server is disabled by default. It can easily be enabled on a per-VM basis either from #vbox_mgr() in the VM
    #uicontrol[Settings], see #myref(<settings-display>), or with the #userinput[VBoxManage] command, as follows:
    ```bash
VBoxManage modifyvm @VM-name --vrde on
    ```

    The RDP server in the #product_name() extension pack supports only audio streams in format 22.05kHz stereo 16-bit.
    If the RDP client requests any other audio format there will be no audio.

    By default, the VRDP server uses TCP port #codeph[3389]. You will need to change the default port if you run more than one VRDP server,
    since the port can only be used by one server at a time. You might also need to change it on Windows hosts since the default port might already
    be used by the RDP server that is built into Windows itself. Ports 5000 through 5050 are typically not used and might be a good choice.

    The port can be changed either in the display settings of the graphical user interface or with the #codeph[-\-vrde-port] option of the
    #userinput[VBoxManage modifyvm] command. You can specify a comma-separated list of ports or ranges of ports. Use a dash between two port
    numbers to specify a range. The VRDP server will bind to _one_ of the available ports from the specified list. For example,
    #userinput[VBoxManage modifyvm #varname[VM-name] --vrde-port 5000,5010-5012] configures the server to bind to one of the ports
    5000, 5010, 5011, or 5012. See #myref(<vboxmanage-modifyvm>).

    The actual port used by a running VM can be either queried with the #userinput[VBoxManage showvminfo]
    command or seen in #vbox_mgr() on the *Runtime* tab of the *Session Information* dialog, which is accessible from the
    *Machine* menu of the VM window.

    #product_name() supports IPv6. If the host OS supports IPv6 the VRDP server will automatically listen for IPv6 connections in addition to IPv4.


=== Common Third-Party RDP Viewers

=== VBoxHeadless, the Remote Desktop Server

=== Step by Step: Creating a Virtual Machine on a Headless Server

=== Separate Mode

=== Remote USB

    As a special feature additional to the VRDP support, #product_name() also supports remote USB devices over the wire.
    That is, an #product_name() guest that runs on one computer can access the USB devices of the remote computer on which
    the VRDP data is being displayed the same way as USB devices that are connected to the actual host. This enables running of virtual
    machines on an #product_name() host that acts as a server, where a client can connect from elsewhere that needs only a network
    adapter and a display capable of running an RDP viewer. When USB devices are plugged into the client, the remote #product_name() server
    can access them.

    For these remote USB devices, the same filter rules apply as for other USB devices. See #myref(<settings-usb>). All you have to do is
    specify Remote, or Any, when setting up these rules.

    Accessing remote USB devices is only possible if the RDP client supports this extension. Some versions of
    #userinput[uttsc], a client tailored for the use with Sun Ray thin clients, support accessing remote
    USB devices. RDP clients for other platforms will be provided in future #product_name() versions.

=== RDP Authentication <vbox-auth>

=== RDP Encryption <vrde-crypt>

    RDP features data stream encryption, which is based on the RC4 symmetric cipher, with keys up to 128-bit. The RC4
    keys are replaced at regular intervals, every 4096 packets.

    RDP provides the following different server authentication methods:

    - *RDP 4* authentication was used historically. With RDP 4, the RDP client does not perform any checks in order to verify the
      identity of the server it connects to. Since user credentials can be obtained using a man in the middle (MITM) attack,
      RDP4 authentication is insecure and should not be used.

    - *RDP 5.1* authentication employs a server certificate for which the client possesses the public key. This way it is guaranteed that the server
      possess the corresponding private key. However, as this hard-coded private key became public some years ago, RDP 5.1 authentication is also insecure.

    - *RDP 5.2 or later* authentication uses Enhanced RDP Security, which means that an external security protocol is used to secure the
      connection. RDP 4 and RDP 5.1 use Standard RDP Security. The VRDP server supports Enhanced RDP Security with TLS protocol
      and, as a part of the TLS handshake, sends the server certificate to the client.

      The #codeph[Security/Method] VRDE property sets the required security method that is used for a connection.
      You can also change this in the VM Settings, Remote Display tab. Valid values are as follows:

      - *Negotiate.* Both Enhanced (TLS) and Standard RDP Security connections are allowed. The security method is negotiated with the client.
      - *RDP.* Only Standard RDP Security is accepted.
      - *TLS.* Only Enhanced RDP Security is accepted. The client must support TLS. This is the default setting.

        The version of OpenSSL used by #product_name() supports TLS versions 1.0, 1.1, 1.2, and 1.3.

      For example, the following command configures a client to use either Standard or Enhanced RDP Security connection:
      ```bash
VBoxManage modifyvm @VM-name --vrde-property "Security/Method=negotiate"
      ```

      If the #codeph[Security/Method] property is set to either Negotiate or TLS, the server uses TLS if the client supports it.
      However, to use TLS the server must have the Server Certificate and the Server Private Key. A Certificate Authority (CA) Certificate is optional.

      If you choose TLS as the security method, #product_name() generates a server key and certificate pair called
      VRDEAutoGeneratedPrivateKey.pem and VRDEAutoGeneratedCert.pem) for the VM. #product_name() also recreates the auto-generated certificate and
      key if they are about to expire, or if one or both are deleted or corrupted.

      To generate a custom server key and certificate pair, with a CA certificate, follow these steps.
      + Create a CA self signed certificate.
        ```bash
openssl req -new -x509 -days 365 -extensions v3_ca \
    -keyout ca_key_private.pem -out ca_cert.pem
        ```

      + Generate a server private key and a request for signing.
        ```bash
openssl genrsa -out server_key_private.pem openssl req -new\
    -key server_key_private.pem -out server_req.pem
        ```

      + Generate the server certificate.
        ```bash
openssl x509 -req -days 365 -in server_req.pem -CA ca_cert.pem \
    -CAkey ca_key_private.pem -set_serial 01 -out server_cert.pem
        ```

      Configure the server to access the required files. For example:
      ```bash
VBoxManage modifyvm @VM-name \
    --vrde-property "Security/CACertificate=path/ca_cert.pem"
VBoxManage modifyvm @VM-name \
    --vrde-property "Security/ServerCertificate=path/server_cert.pem"
VBoxManage modifyvm @VM-name \
    --vrde-property "Security/ServerPrivateKey=path/server_key_private.pem"
      ```

      Note that #product_name() does not maintain custom certificates. You are responsible for keeping these updated.

    As the client that connects to the server determines what type of encryption will be used, with
    #userinput[rdesktop], the Linux RDP viewer, use the #codeph[-4] or #codeph[-5] options.


=== Multiple Connections to the VRDP Server <vrde-multiconnection>

    The VRDP server of #product_name() supports multiple simultaneous connections to the same running VM from different clients.
    All connected clients see the same screen output and share a mouse pointer and keyboard focus. This is similar to several people
    using the same computer at the same time, taking turns at the keyboard.

    The following command enables multiple connection mode:
    ```bash
VBoxManage modifyvm @VM-name --vrde-multi-con on
    ```


=== Multiple Remote Monitors

    To access two or more remote VM displays you have to enable the VRDP multiconnection mode. #myref(<vrde-multiconnection>).

    The RDP client can select the virtual monitor number to connect to using the #codeph[domain] login
    parameter (#codeph[-d]). If the parameter ends with #codeph[@] followed by a number, #product_name()
    interprets this number as the screen index. The primary guest screen is selected with #codeph[\@1],
    the first secondary screen is #codeph[\@2], and so on.

    The Microsoft RDP 6 client does not let you specify a separate domain name. Instead, enter
    #codeph[#varname[domain]\\#varname[username]] in the *Username* field. For example, #codeph[\@2\\#varname[name]].
    #varname[name] must be supplied, and must be the name used to log in if the VRDP server is set
    up to require credentials. If it is not, you may use any text as the username.


=== VRDP Video Redirection

    The VRDP server can redirect video streams from the guest to the RDP client. Video frames are compressed using
    the JPEG algorithm allowing a higher compression ratio than standard RDP bitmap compression methods. It is
    possible to increase the compression ratio by lowering the video quality.

    The VRDP server automatically detects video streams in a guest as frequently updated rectangular areas. As a
    esult, this method works with any guest operating system without having to install additional software in the
    guest. In particular, the Guest Additions are not required.

    On the client side, however, currently only the Windows 7 Remote Desktop Connection client supports this feature.
    If a client does not support video redirection, the VRDP server falls back to regular bitmap updates.

    The following command enables video redirection:
    ```bash
VBoxManage modifyvm @VM-name --vrde-video-channel on
    ```

    The quality of the video is defined as a value from 10 to 100 percent, representing a JPEG compression level,
    where lower numbers mean lower quality but higher compression. The quality can be changed using the following command:
    ```bash
VBoxManage modifyvm @VM-name --vrde-video-channel-quality 75
    ```


=== VRDP Customization

    You can disable display output, mouse and keyboard input, audio, remote USB, or clipboard individually in the VRDP server.

    The following commands change the corresponding server settings:
    ```bash
VBoxManage modifyvm @VM-name --vrde-property Client/DisableDisplay=1
VBoxManage modifyvm @VM-name --vrde-property Client/DisableInput=1
VBoxManage modifyvm @VM-name --vrde-property Client/DisableUSB=1
VBoxManage modifyvm @VM-name --vrde-property Client/DisableAudio=1
VBoxManage modifyvm @VM-name --vrde-property Client/DisableClipboard=1
VBoxManage modifyvm @VM-name --vrde-property Client/DisableUpstreamAudio=1
    ```

    To reenable a feature, use a similar command without the trailing 1. For example:
    ```bash
VBoxManage modifyvm @VM-name --vrde-property Client/DisableDisplay=
    ```


== Teleporting

== VBoxHeadless

