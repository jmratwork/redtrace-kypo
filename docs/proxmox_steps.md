Operation RedTrace : Steps in Proxmox VE for cybersecurity scenario with Ansible and PowerShell

Keywords: cybersecurity, scenario, MITRE Caldera , Wazuh , playbooks, Ansible, scripts, PowerShell, Proxmox VE, virtual and machines.

- Description of the cybersecurity scenario

Operation RedTrace is an immersive cybersecurity training scenario that simulates a small enterprise under attack by a sophisticated adversary. Participants assume both red t eam and blue t eam roles. The red t eam uses MITRE Caldera for automated adversary emulation, while the blue t eam uses Wazuh (a SIEM/XDR platform) for threat detection and response. Trainees will deploy attacks via Caldera and detect/ respond via Wazuh .

- Preparing the base images

- Import or upload to Proxmox VE the ISOs or templates for Kali Linux 2025.1 , Ubuntu 22.04 and Windows Server 2019 .

Figure 1 : grits location3.

- Create local or remote storage to store VM disks.

- Configuring the virtual network

- In Proxmox VE create a bridge (e.g . vmbr1) or an isolated network and assign it the subnet 172.25.0.0/24 as shown in the topology.

You must select Linux Bridge (in Proxmox VE) to configure the virtual network.

Figure 2 : Creation of Linux Bridge.

This option will allow you to create the required bridge ( vmbr1 ) to connect the virtual machines and assign the indicated subnet ( 172.25.0.0/24 ) following the topology proposed in the scenario.

Figure 3: Creating the Linux Bridge .

Figure 4 : Initially, we did not have permission to create the Linux Bridge.

This bridge will function as an isolated internal network for your VMs, which is ideal for cybersecurity labs such as Operation RedTrace. Make sure you then assign vmbr1 as the network interface on each of the VMs.

- Make sure your control machine has connectivity to that network to run Ansible.

- Create the virtual machines

- For each host, define the CPUs and RAM specified in topology.yaml (for example, the SIEM-Node VM uses 4 CPUs and 8 GB of RAM).

Example:

- Configure the network cards in vmbr1 with the IPs:

- 172.25.0.10 Audit-Control-01

- 172.25.0.20 WebServer-01

- 172.25.0.30 FileServer-01

- 172.25.0.40 DomainController

- 172.25.0.50 SIEM-Node

- 172.25.0.60 Ansible-Control

Figure 5. Topology.

- Prepare the Ansible control machine

Resource

Recommended value

Comment

CPU

2 vCPU

Sufficient to perform moderate sequential or parallel tasks

RAM

2 GB

To run Ansible and load medium-sized inventories without problems

Disc

20 GB

Space for system, Ansible, logs, inventory, and templates

Web

Network access vmbr1

Must have direct connectivity to the IPs of the target VMs

OS

Ubuntu 22.04/24 .04.2 / Kali / Debian

Debian-based for easy compatibility with Ansible

Table 1 : Dimensioning of the Ansible control machine (Ansible-Control).

To automate the configuration of VMs, we will use Ansible via a control machine (the "management machine"). This can be your own PC, the Proxmox VE host, or another dedicated VM. The important thing is that from it you can establish SSH connection to the Linux machines and WinRM connection to the Windows machines on the 172.25.0.0/24 network.

Options for the control machine:

- From your physical workstation: If your PC can access the VMs' network (for example, if the Proxmox VE host has IP at 172.25.0.0/24 and you have direct route/network), you could manage everything from your own machine by installing Ansible there (Linux or WSL on Windows). This option requires configuring routes or NAT properly.

- Control VM inside Proxmox VE : Create an additional VM (for example, a small Ubuntu 22.04 VM or even use Kali Audit-Control-01 if you prefer) to act as an Ansible node. You can connect it both to the internal vmbr1 network (perhaps assigning it 172.25.0. 100 as a free IP) and to the Internet ( e.g. by adding an interface on vmbr0 NAT) so that you can install Ansible and download roles if needed. Using a control VM has the advantage of not depending on the configuration of your PC and working within the Proxmox VE environment itself.

We will assume that you already have a Linux environment with access to the 172.25.0.0/24 network and Ansible installed. If not, install Ansible:

- On Debian/Ubuntu: sudo apt update && sudo apt install -y ansible

- On other distros: use the corresponding package manager (e.g. dnf install ansible on Fedora) or pip. On Kali Linux, Ansible usually comes pre-installed or is readily available via apt.

Next, define the hosts inventory for Ansible. Create a text file (e.g . hosts.ini or inventory.ini) containing the connection details for each VM. You can organise it by groups (Linux/Windows) or list them all together.

Explanation of the inventory:

- Under [linux] we list the 3 Linux machines. For each one we indicate:

- ansible_host: the reachable IP or hostname (we use the static IPs assigned).

- ansible_user: the user that Ansible will log in with. Here we would use the user created during the installation (for example, in Kali we use kali, in Ubuntu ubuntu or another that has sudo).

- ansible_password: the password for that user (if you configured SSH key authentication, instead of password you would use ansible_ssh_private_key_file=< key_path>).

- ansible_become=true and become options: this tells Ansible that it will elevate privileges (sudo) for tasks that require it. Playbooks use become: yes, so we must allow Ansible to do sudo. If your user does not have sudo without password, you can add ansible_become_password=<PASS> with the sudo password (in many lab environments, created users have sudo without password, in which case you don't need to specify the password).

- Under [windows] we list the 2 Windows machines. We indicate:

- ansible_host: IP of the host.

- ansible_user: usually "Administrator" (the local admin account). If you had created another user with admin permissions and WinRM enabled, you could use it, but on Windows the Administrator account is usually the easiest one for initial configuration.

- ansible_password: the password for that Administrator (as you set it when installing Windows).

- ansible_connection= winrm: We tell Ansible to use WinRM instead of SSH.

- ansible_winrm_transport= ntlm: WinRM authentication method. For non-domain-joined machines, NTLM works with the Administrator account. Alternatively you could use credssp or basic (by enabling BasicAuth in WinRM), but NTLM is usually enabled by default.

- ansible_winrm_server_cert_validation=ignore: this tells Ansible to ignore WinRM TLS certificate validation. If we were using WinRM over HTTPS with a self-signed certificate this would avoid errors. You can use WinRM over HTTP (5985) without encryption within a secure lab network. If you wanted more security, you could configure WinRM with HTTPS on Windows hosts . This second option has been chosen for the scenario .

Save this inventory file. Before continuing, perform a connectivity test to all hosts:

- Try connecting via SSH to the Linux: for example , from the Ansible machine run ssh kali@172.25.0.10 for Audit-Control-01 and verify that you can log in (accept the host fingerprint when prompted). If there are problems, check IPs, firewall (SSH enabled?), credentials, etc.

- Test WinRM to Windows: Ansible does not have a simple way to test WinRM without a module, but you can use the connection test module: ansible -i hosts.ini windows -m win_ping -u Administrator -k This will attempt to ping WinRM on both Windows. Add -k to prompt for the password (or configure in the inventory as we did). If it responds "pong", you have access. If not, check:

- WinRM is running: on Windows, winrm quickconfig if not done before.

Figure 6 : winrm quickconfig

- That the password is correct.

- Windows firewall allows WinRM. Quickconfig usually opens port 5985 in private/domain profile . If your Windows thinks that network 172.25.0.0/24 is Unidentified network = Public profile , the firewall will block WinRM. You can work around this by temporarily disabling firewall in public profile (Set-NetFirewallProfile -Profile Public -Enabled False in PowerShell) or by changing the network to Private in the Windows network settings.

- If you get a certificate error, make sure you have ansible_winrm_server_cert_validation=ignore or use http (by default WinRM listener on HTTP 5985 is active after quickconfig).

- Make sure every host in inventory is reachable. Fixing any connection problems now will make running playbooks much smoother.

Important: The control machine must have network access to the VMs. If you are using your PC outside of Proxmox VE , you will probably need the Proxmox VE host to have IP on the 172.25.0.0/24 network and a route from your PC (via VPN, routing, etc.). The simplest solution is usually to run Ansible from a VM inside the Proxmox VE attached to vmbr1, eliminating external network complications. This solution has been chosen for the scenario.

The following image shows the Ansible-Control control machine with its newly installed operating system:

Figure 7 : Ansible-Control with the newly installed operating system.

- Execute the created playbooks

- In Ansible-Control run set_static_ip_*. These playbooks assign a static IP to the machines for the network they were created for. The following image shows a successful execution of the set_static_ip_linux_netplan playbook .yml .

Figure 8 : ansible-playbook -i hosts_ip.ini set_static_ip_linux_netplan.yml --limit SIEM-Node --ask-pass --ask-become-pass

ansible-playbook -i hosts_ip.ini set_static_ip_linux_netplan.yml --limit SIEM-Node --ask-pass --ask-become-pass

ansible-playbook -i hosts_ip.ini set_static_ip_linux_nmcli.yml --limit Audit-Control-01 --ask-pass --ask-become-pass

- On Audit-Control-01 run install_caldera_server.yml. This playbook installs the MITRE Caldera server and creates a systemd service listening on port 8888.

ansible-playbook -i hosts.ini install_caldera_server.yml -l Audit-Control-01 --ask-pass --ask-become-pass

Before running this playbook:

Figure 9 : ansible-playbook -i hosts.ini install_caldera_server.yml -l Audit-Control-01 --ask-pass --ask-become-pass (before).

After running this playbook:

Figure 10 : ansible-playbook -i hosts.ini install_caldera_server.yml -l Audit-Control-01 --ask-pass --ask-become-pass ( after ).

- In SIEM-Node run install_wazuh_manager.yml to deploy Wazuh, Elasticsearch, Kibana, Logstash and Filebeat.

ansible-playbook -i hosts.ini install_wazuh_manager.yml -l SIEM-Node --ask-pass --ask-become-pass

Before running this playbook:

Figure 11 : ansible-playbook -i hosts.ini install_wazuh_manager.yml -l SIEM-Node --ask-pass --ask-become-pass (before).

After running this playbook:

Figure 12 : ansible-playbook -i hosts.ini install_wazuh_manager.yml -l SIEM-Node --ask-pass --ask-become-pass (after).

- Change the DomainController host name to a more appropriate one. It is good practice to use a more meaningful name. We had with this name : WIN-4QVMJAS74TL We put this one: dc1

To do this, we open PowerShell .

And we execute:

Rename-Computer -NewName "dc1" -Restart

Now, to generate a self-signed certificate in order to launch the set_static_ip_windows.yml playbook :

New-SelfSignedCertificate `

-DnsName "dc1", " 172.16.21.114 " `.

-CertStoreLocation "Cert:\LocalMachine\My".

To view the certificate you generated:

Get-ChildItem -Path Cert:\LocalMachine\My | Select-Object Subject, Thumbprint, NotAfter

To register the HTTPS listener:

winrm create winrm/config/Listener?Address=*+Transport=HTTPS '@{{Hostname=" dc1 "; CertificateThumbprint=" certificate_you_generated "}''

And you should see your new HTTPS listener if you run :

winrm enumerate winrm/config/listener

In DomainController we add a new Firewall rule:

$port=5986

netsh advfirewall firewall add rule name="Windows Remote Management (HTTPS-In)" dir=in action=allow protocol=TCP localport=$port

In DomainController we enable basic authentication:

Set-Item -Path WSMan:\localhost\Service\Auth Basic -Value $true

Restart-Service winrm

And we check that it has set it to true by executing:

winrm get winrm/config/service

After this, in Ansible-Control, before running our playbook we can do:

ansible -i hosts_ip .ini dc1 -m win_ping

Figure 13 : ansible -i hosts_ip.ini dc1 -m win_ping

We assign the static IP to DomainController (dc1) from Ansible-Control:

ansible-playbook -i hosts_ip .ini set_static_ip_windows.yml --limit dc1

Figure 14 : ansible-playbook -i hosts_ip.ini set_static_ip_windows.yml --limit dc1

To transfer files from the host OS to the DomainController machine hosted by Proxmox VE:

Install the OpenSSH server on DomainController (Windows Server).

Add-WindowsCapability -Online -Name OpenSSH.Server~ ~~~0.0.1.0

Figure 15 : OpenSSH server installation.

Start-Service sshd

Set-Service -Name sshd -StartupType 'Automatic' -StartupType 'Automatic' Set-Service -Name sshd -StartupType 'Automatic

Open port 22 on the firewall.

New-NetFirewallRule -Name "sshd" -DisplayName "OpenSSH Server (SFTP)" `

-Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22

Check that it is listening.

Get-Service sshd

netstat -an | findstr :22

Connect from WinSCP

- Protocol: SFTP

- Host name: Windows Server IP ( e.g. 172.16.21.114 )

- Port number: 22

- Username: local user ( e.g. Administrator ).

- Password: password for that user.

The following image shows the established connection. And the transfer of the file generate_winrm_cert_dc1 .ps1 into the Desktop/files_redtrace folder.

Figure 16 : File transfer via WinSCP.

And from DomainController we execute the PowerShell script generate_winrm_cert_dc1.ps1.

Be sure to allow temporary execution:

Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process

.\generate_winrm_cert_dc1.ps1

- In DomainController we run the PowerShell script promote .ps1 to promote it to domain controller of the redtrace.local forest.

.\promote.ps1

And also:

.\domain.ps1

- In FileServer-01 we will have to run windows_server_setup .ps1 and join the redtrace.local domain. To get to that step, we will have to configure this machine with a Windows Server.

The following image shows the option to install Windows Server.

Figure 17 : Windows Server option to be installed.

In the following image, the network adapter is configured with VirtIO from the Windows Server Device Manager.

Figure 18 : Network adapter configuration with VirtIO.

In the following image the network adapter is installed.

Figure 19 : Network adapter installed.

In the following image we update the operating system.

Figure 20 . Upgrading Windows Server.

In the following image the operating system is already upgraded.

Figure 21 : Upgraded Windows Server.

- Change the hostname of FileServer-01 to a more appropriate one. It is good practice to use a more meaningful name. We had this name: WIN-5T1T50HVRFH We put this one: fs1

To do this, we open PowerShell.

And we execute:

Rename-Computer -NewName "fs1" -Restart

Now, to generate a self-signed certificate in order to launch the set_static_ip_windows.yml playbook:

New-SelfSignedCertificate `

-DnsName " fs1 ", " 172.16.21.189 " `, " 172.16.21.189 " `, " 172.16.21.189 " `.

-CertStoreLocation "Cert:\LocalMachine\My".

To view the certificate you generated:

Get-ChildItem -Path Cert:\LocalMachine\My | Select-Object Subject, Thumbprint, NotAfter

To register the HTTPS listener:

winrm create winrm/config/Listener?Address=*+Transport=HTTPS '@{{Hostname=" fs1 "; CertificateThumbprint=" certificate_that_you_generated "}''

And you should see your new HTTPS listener if you run:

winrm enumerate winrm/config/listener

In FileServer-01 we add a new Firewall rule:

$port=5986

netsh advfirewall firewall add rule name="Windows Remote Management (HTTPS-In)" dir=in action=allow protocol=TCP localport=$port

In FileServer-01 we enable basic authentication:

Set-Item -Path WSMan:\localhost\Service\Auth Basic -Value $true

Restart-Service winrm

And we check that it has set it to true by executing:

winrm get winrm/config/service

After this, in Ansible-Control, before running our playbook we can do:

ansible -i hosts_ip .ini fs1 -m win_ping

Figure 22 : ansible -i hosts_ip.ini fs1 -m win_ping

We assign the static IP to FileServer-01 ( fs1 ) from Ansible-Control:

ansible-playbook -i hosts_ip .ini set_static_ip_windows.yml --limit fs1

Figure 23 : ansible-playbook -i hosts_ip.ini set_static_ip_windows.yml --limit fs1

To transfer files from the host OS to the FileServer-01 machine hosted by Proxmox VE:

Install the OpenSSH server on FileServer-01 (Windows Server).

Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0

Figure 24 . OpenSSH server installation.

Start-Service sshd

Set-Service -Name sshd -StartupType 'Automatic' -StartupType 'Automatic' Set-Service -Name sshd -StartupType 'Automatic

Open port 22 on the firewall.

New-NetFirewallRule -Name "sshd" -DisplayName "OpenSSH Server (SFTP)" `

-Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22

Check that it is listening.

Get-Service sshd

netstat -an | findstr :22

Connect from WinSCP

- Protocol: SFTP

- Host name: Windows Server IP ( for example, 172.16.21.189 )

- Port number: 22

- Username: local user ( e.g. Administrator ).

- Password: password for that user.

In the following image you can see the connection established. And the transfer of the file generate_winrm_cert_fs1 .ps1 inside the Desktop/files_redtrace folder.

Figure 25 : File transfer via WinSCP.

And from FileServer-01 we run the PowerShell script generate_winrm_cert_fs1 .ps1.

Be sure to allow temporary execution:

Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process

.\generate_winrm_cert_fs1.ps1

In FileServer-01 we now run the PowerShell script windows_server_setup.ps1 and join the redtrace.local domain.

.\windows_server_setup.ps1

From fs1 (logged in as local user . \Administrator )

Open PowerShell. Run these commands:

ipconfig /flushdns

gpupdate /force

This clears DNS cache and forces domain policy update (GPO).

Restart the computer:

shutdown /r /t 0

Figure 26 : Logging in now as REDTRACE\Administrator

- Then install the Wazuh agents:

- Towards WebServer-01 use install_wazuh_agent_linux.yml to register the agent with the SIEM at 172.25.0.50 . If you have not yet configured the static IP of WebServer-01 run:

ssh josemaria@172.25.0.20

Figure 27 : WebServer-01 fingerprint .

For the WebServer-01 virtual machine fingerprint.

ansible-playbook -i hosts_ip.ini set_static_ip_linux_netplan.yml -l WebServer-01 --ask-pass --ask-become-pass

Now it is:

ansible-playbook -i hosts.ini install_wazuh_agent_linux.yml -l WebServer-01 --ask-pass --ask-become-pass

Figure 28 : ansible-playbook -i hosts.ini install_wazuh_agent_linux.yml -l WebServer-01 --ask-pass --ask-become-pass

- On FileServer-01 and DomainController run the PowerShell script install_wazuh_agent_windows. ps1 to install the agent and Sysmon. You must run this script on FileServer-01 (fs1) and DomainController (dc1) once both are already joined to the Active Directory domain.

.\install_wazuh_agent_windows.ps1

- Verify deployment

- Check that the Wazuh agents are correctly registered in the SIEM.

- Access Caldera (https://172.25.0.10:8888 by default) and the Kibana interface (usually at https://172.25.0.50:5601) to validate the services.

- Conclusions

By following all the steps detailed above, you will have recreated in Proxmox VE the complete Operation RedTrace scenario, with its isolated internal network, the five virtual machines configured, and the automation through Ansible of the roles and services (AD, SIEM, agents, etc.).

Figure 29 : In total, 5 virtual machines plus 1 control virtual machine.

With this document, we have expanded the explanations in the white paper entitled "Operation RedTrace - KYPO Edition" so that any reader, even without previous in-depth experience with Proxmox VE , can follow the unambiguous step-by-step guide to recreating the Operation RedTrace scenario.

On completion:

- The red team (Kali with Caldera) is ready to launch attack simulations.

- The blue team (Wazuh SIEM) is monitoring the critical endpoints (web server, file server and DC).

- The domain infrastructure is operational to support typical corporate network interactions (users, authentications, file sharing).

- All within an isolated virtual environment but faithful to a real environment, thanks to Proxmox VE.

Final recommendation: Document any additional configuration or credentials set up (e.g. domain Admin password, users created, etc.) so as not to lose them. Maintain stable state snapshots . The following image shows different snapshots created for the DomainController (dc1) machine.

Figure 30 : DomainController snapshots (as of 12 June 2025).

And consider cloning VMs if you are going to test variants. You can now proceed with the desired cybersecurity practices in this lab, knowing that you have a solid, reproducible foundation.

The programmed source code (Ansible playbooks, PowerShell scripts, etc.) , which we have been using, is hosted in a ( private ) repository on GitHub with the possibility of access.

Figure 31: Repository on GitHub.

Finally, the documentation consulted (Proxmox VE, Ansible, PowerShell, etc.) is extensive and its reading allows new cybersecurity scenarios to be envisaged as a continuation of this one.

- References

All URL links are available as of 22 June 2025.

Ansible (2025, 22 June). Documentation .

https://docs.ansible.com

Draw.io (2025, 22 June). Security-first diagramming for teams .

https://www.drawio.com

MITRE Caldera (2025, 22 June). A Scalable, Automated Adversary Emulation Platform.

https://caldera.mitre.org

PowerShell (2025, 22 June): What is PowerShell? Microsoft.

https://learn.microsoft.com/es-es/powershell/scripting/overview?view=powershell-7.5

Proxmox VE (2025, 22 June). Administration Guide. Release 8.4.0 . 636 pages.

https://pve.proxmox.com/pve-docs/pve-admin-guide.pdf

Wazuh (2025, 22 June). The Open Source Security Platform.

https://wazuh.com
