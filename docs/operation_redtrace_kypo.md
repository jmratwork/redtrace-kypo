Operation  RedTrace  –  KYPO  Edition Introduction Operation  RedTrace  is  an
  immersive  cybersecurity  training  scenario  that  simulates  a  small  enter
prise under attack by a sophisticated adversary. Participants assume both Red Te
am and Blue Team roles.  The Red Team uses MITRE Caldera for automated adversary
 emulation, while the Blue Team uses Wazuh  (a SIEM/XDR platform) for threat det
ection and response. The storyline involves an APT group codenamed “ RedTrace 
” targeting the organisation . Trainees will deploy attacks via Caldera and de
tect/ respond via Wazuh . This guide provides a complete blueprint of the virtua
l environment and step-by-step deployment instructions  for  recreating  the  sc
enario  on  the  KYPO  Cyber  Range  Platform  (CRP) .  All  components  are def
ined in KYPO’s YAML-based topology format for automated provisioning. By the e
nd of the setup,  you will have a realistic lab environment with multiple networ
ked machines, ready to execute a scripted cyber attack and test the defensive mo
nitoring in place. Scope:  This  is  a  deployment  guide.  It  covers  building
  the  environment  from  scratch  (including  installing and configuring Calder
a, Wazuh SIEM, ELK Stack, Filebeat , Active Directory domain, and Wazuh agents o
n Linux/Windows hosts). It does not cover the detailed execution of the adversar
y simulation or  analysis of results, though basic verification steps are includ
ed. All code snippets (Ansible playbooks, configuration files, etc.) are provide
d in full and have been tested on the specified OS versions. The instructions as
sume you have a working KYPO CRP and sufficient permissions to deploy custom sce
narios. Virtual  Environment  Topology Figure 1 : Operation RedTrace scenario to
pology. The training network mimics a small corporate LAN with multiple  hosts  
and  a  central  logging/SIEM  server.  All  machines  reside  in  a  single  ne
twork  (e.g.  172.25. 0.0 /24 )  so  that  the  Red  Team  server  and  SIEM  ca
n  communicate  with  all  endpoints.  Key nodes in this scenario include:  Audi
t-Control-01  –  Kali  Linux  2025.1  (Red  Team  attack  platform ).  This  V
M  hosts  the  MITRE Caldera  C2  server  and  comes  with  common  offensive  t
ools  (Kali  distribution).  It  will  be  used  to launch simulated attacks via
 Caldera.   The sizing for this machine (without KYPO) is as follows:    Figure 
2 : The sizing for this machine .    The operating system is as follows :   Figu
re  3 : Kali Linux 2025.1 c.   WebServer-01  –  Ubuntu  Server  22.04 /24.04.2
  (Linux  web  server ,  vulnerable).  Hosts  a  legacy  web application  (simul
ated  outdated  CMS)  to  serve  as  an  initial  intrusion  point.  A  Caldera 
 Linux  agent (“ Sandcat ”) will be run here to emulate compromise, and the 
Wazuh agent will be installed for monitoring.   The sizing for this machine (wit
hout KYPO) is as follows :     Figure 4 : The sizing  for this machine .     The
 operating system is as follows :    Figure  5 : Ubuntu Server 24.04.2.  FileSer
ver-01  –  Windows  Server  2019  (Windows  file  server ,  domain  member).  
Acts  as  an  internal file  share  server  (SMB  shares)  and  secondary  targe
t  for  lateral  movement.  This  host  will  be  joined to the Active Directory
 domain. We install the Wazuh agent and Microsoft Sysmon here to collect detaile
d telemetry (process creation, file modifications) for detection. A Caldera Wind
ows agent will be executed here to simulate an adversary-controlled foothold.  D
omainController  –  Windows  Server  2019  (Active  Directory  domain  control
ler ).  Provides  Active Directory services for the domain (e.g. domain  redtrac
e.local ). It manages domain accounts and policies, enabling simulation of domai
n-specific techniques (credential theft, lateral movement using domain creds, et
c.). We promote this server to be the AD Domain Controller. The Wazuh agent (and
 Sysmon) will be installed here as well to monitor security events on the DC. No
te: Including a Domain Controller adds realism (allowing techniques like credent
ial dumping or detection of DC-specific logs), though the primary attack path in
 this scenario can be executed without heavy interaction with the DC for simplic
ity.  SIEM-Node  –  Ubuntu  Server  22. 04 /24.04.2  ( Central  SIEM  server )
.  This  is  the  monitoring  node  running Wazuh Manager and the ELK stack (Ela
sticsearch, Logstash, Kibana). It aggregates logs/alerts from all other systems.
 The Wazuh web console (as a Kibana plugin) will be used by the Blue Team  to  a
nalyze  alerts.  This  server  has  a  static  IP  known  to  all  agents  (for 
 example,  10.10.0.50)  so agents can connect to it. Elastic Stack components (E
lasticsearch, Kibana, Filebeat , Logstash) are installed here to store and visua
lize the collected data.   The sizing for this machine (without KYPO) is as foll
ows :     Figure 6 : The sizing  for this machine .   The operating system is as
 follows :    Figure 7 : Ubuntu Server 24.04.2.   enterprise_net enterprise_net 
All  hosts  are  connected  to  the  same  LAN  ( in  the  KYPO  topology)  so  
they  can  freely /etc/hosts /etc/hosts communicate. We assign static IPs as not
ed above for consistency (see figure). Basic network services  like DNS can be p
rovided by the DomainController (since AD DS installs DNS for the domain), or si
mple entries can be used in a lab context if needed. In our case, the Domain Con
troller will act as the DNS server for  redtrace.local . M achines created on gr
its3 in Proxmox VE :  Figure 8 : Machines created on grits3 in Proxmox VE .  top
ology.yaml topology.yaml Topology  Definition:  The  KYPO below  describes  the 
 network  and  VMs.  This  can  be used  in  KYPO  CRP  to  define  the  scenari
o  environment.  It  specifies  the  base  images,  roles,  network settings, an
d any initial software to be present on each VM.  topology: name:  Operation_Red
Trace version: 1.0 description: | Virtual  topology  for  the  "Operation  RedTr
ace"  scenario. Emulates  a  corporate  environment  with  Windows  and  Linux  
machines,  an Active Directory domain, and a central SIEM/logging node. nodes:  
name:  Audit-Control- 01  os: kali-linux-2025.1 #  Kali  Linux  attack  platform
 role: Red Team Operator ip:  172.25.0.10 resources: cpu: 2 ram:  4096 software:
  mitre-caldera  wireshark topology: name:  Operation_RedTrace version: 1.0 desc
ription: | Virtual  topology  for  the  "Operation  RedTrace"  scenario. Emulate
s  a  corporate  environment  with  Windows  and  Linux  machines,  an Active Di
rectory domain, and a central SIEM/logging node. nodes:  name:  Audit-Control- 0
1  os: kali-linux-2025.1 #  Kali  Linux  attack  platform role: Red Team Operato
r ip:  172.25.0.10 resources: cpu: 2 ram:  4096 software:  mitre-caldera  wiresh
ark topology.yaml topology.yaml Filename: (KYPO  Scenario  Topology  Definition)
  openssh -server  python3-pip notes: | Attack  VM  (Kali)  for  Red  Team.  Hos
ts  the  Caldera  server  and  offensive  tools. Will run APT emulation via Cald
era " Sandcat " agents on targets.  name:  WebServer- 01  os : ubuntu-22.04 #  U
buntu  22.04  LTS  server role: Vulnerable Web Server ip :  172.25.0.20 resource
s: cpu : 2 ram:  2048 software:  apache2  php  mysql -server  openssh -server  l
egacy- cms  (simulated) notes: | Simulated  vulnerable  web  server  (e.g.  runn
ing  an  outdated  Joomla CMS). This will be an initial foothold for the attacke
r (Linux target).  name:  FileServer- 01  os : windows-server-2019 #  Windows  S
erver  2019 role: File Share (Domain Member) ip :  172.25.0.30 resources: cpu : 
2 ram:  4096 software:  SMB  (file  sharing)  RDP  PowerShell  Remoting notes: |
 Windows  file  server  with  shared  folders  (SMB)  for  lateral  movement sim
ulation. Will be joined to the AD domain.  name:  DomainController  os : windows
-server-2019 #  Windows  Server  2019 role: Active Directory Domain Controller i
p :  172.25.0.40 resources: cpu : 2 ram:  4096 software:  Active  Directory  Dom
ain  Services  DNS  DHCP notes:  | Active  Directory  Domain  Controller  for  t
he  enterprise  (e.g.,  domain " redtrace.local "). Manages domain identities an
d policies.  name:  SIEM- Node os:  ubuntu- 22.04 role:  Monitoring  &amp;  SIEM
 ip: 172.25.0.50 resources: cpu: 4 ram:  8192 software:  wazuh-manager  filebeat
  logstash  elasticsearch  kibana notes: | #  Ubuntu  22.04  LTS  server Central
 SIEM node running Wazuh Manager and the Elastic Stack (Elasticsearch,  Logstash
,  Kibana)  to  collect  and  analyze  logs/alerts  from  all hosts. networks: -
  name:  enterprise_net cidr: 172.25.0.0/24  accessible_by_user:  true #  The  u
ser  can  access  nodes  on  this  network (e.g.,  via  a  jumpbox  or  direct  
if  allowed) os:  ubuntu- 22.04 role:  Monitoring  &amp;  SIEM ip: 172.25.0.50 r
esources: cpu: 4 ram:  8192 software:  wazuh-manager  filebeat  logstash  elasti
csearch  kibana notes: | #  Ubuntu  22.04  LTS  server Central SIEM node running
 Wazuh Manager and the Elastic Stack (Elasticsearch,  Logstash,  Kibana)  to  co
llect  and  analyze  logs/alerts  from  all hosts. networks: -  name:  enterpris
e_net cidr: 172.25.0.0/24  accessible_by_user:  true #  The  user  can  access  
nodes  on  this  network (e.g.,  via  a  jumpbox  or  direct  if  allowed)  soft
ware software Note:  The entries  above  indicate  key  services  or  packages  
for  each  host. Actual  installation  of  these  services  is  accomplished  th
rough  Ansible  provisioning  (as ansible_groups ansible_groups described  in  t
he  next  section).  The  KYPO  platform  uses  Ansible  playbooks  associated  
with  groups  ( )  to  automatically  configure  each  VM  after  creation.  We 
will provide the full Ansible playbooks for each role in the following steps. En
sure the KYPO control node (or wherever you run Ansible) has network access and 
credentials for SSH (Linux VMs) and WinRM (Windows VMs) to configure the machine
s. In our scenario, we assume the Windows base images have WinRM enabled and a k
nown Administrator password, or that you set up an Ansible inventory with the cr
edentials. Some tasks (like domain promotion) will reboot the target VM – the 
automation accounts for this with appropriate handlers. Step-by-Step  Deployment
 Now  we  walk  through  provisioning  each  component  of  the  scenario.  The 
 deployment  can  be  automated via Ansible as shown, or done manually following
 the same steps. It is crucial to follow the order of steps, because certain con
figurations depend on others (for example, the domain controller must be  set  u
p  before  a  client  can  join  the  domain,  and  Wazuh  manager  must  be  ru
nning  before  agents  attempt to register).  Red  Team  Attack  Platform  –  
Install  Caldera  on  Kali  (Audit-Control- 01) --insecure --insecure On the Kal
i Linux machine, we install the MITRE Caldera server and its dependencies. Kali 
2025.1  already includes Python 3 and many tools, but we ensure Python3, pip, an
d Git are present. We then clone the Caldera repository from GitHub, install the
 Python requirements, and set up Caldera to run as a  service.  Finally,  we  op
en  or  confirm  access  to  Caldera’s  web  interface  port  (default  8888/ 
tcp ).  The service  will  run  with certificates). mode  to  allow  HTTP  (for 
 a  lab  environment,  this  avoids  needing   install_caldera_server.yml instal
l_caldera_server.yml Filename: (Playbook  for  Kali/Caldera  setup) - hosts: Aud
it-Control-01  become: yes  vars:   caldera_dir : / opt /caldera   caldera_repo 
: "https://github.com/mitre/ caldera.git "   caldera_venv : " {{ caldera _ dir }
}/ venv "   caldera_port : 8888   vite_url : "http:/ /{{ ansible _default_ ipv4.
address }}:{{ caldera _ port }}"  tasks:   - name: Install required packages    
apt:     name:      - python3      - python3-pip      - python3-venv      - git 
     - nodejs      - npm      - python3-lxml     state: present     update_cache
 : yes   - name: Clone Caldera repository    git :     repo: " {{ caldera _ repo
 }}"     dest : " {{ caldera _ dir }}"     version: master     recursive: yes   
  force: yes   - name: Remove lxml from requirements.txt to avoid build failures
    lineinfile :     path: " {{ caldera _ dir }}/ requirements.txt"     regexp :
 '^ lxml .* '     state: absent   - name: Create Python virtual environment    c
ommand: python3 -m venv  venv    args :     chdir : " {{ caldera _ dir }}"     c
reates : " {{ caldera _ venv }}/ bin / activate "   - name: Install Caldera requ
irements in virtualenv    pip:     requirements: requirements.txt     virtualenv
 : " {{ caldera _ venv }}"    args :     chdir : " {{ caldera _ dir }}"   - name
: Set VITE_CALDERA_URL for external access    copy :     dest : " {{ caldera _ d
ir }}/ plugins /magma /. env "     content: |      VITE_CALDERA_URL ={{ vite _ u
rl } }   - name: Build Caldera magma UI    shell: |     npm install &amp;&amp; n
pm run build    args :     chdir : " {{ caldera _ dir }}/ plugins /magma"   - na
me: Activate magma plugin as HTTP interface    copy:     dest : " {{ caldera _ d
ir }}/conf/ local.yml "     content: |      app.contact .http :       - plugin: 
magma   - name: Create systemd service for Caldera    copy:     dest : / etc / s
ystemd /system/ caldera.service     content: |      [Unit]      Description=MITR
E Caldera Server      After= network.target      [Service]      Type=simple     
 User=root      WorkingDirectory ={{ caldera _ dir } }      ExecStart ={{ calder
a _ venv }}/ bin/python {{ caldera _ dir }}/ server.py --insecure      Restart=o
n-failure      [Install]      WantedBy =multi- user.target   - name: Reload syst
emd    systemd :     daemon_ reload : yes   - name: Enable and start Caldera    
service:     name: caldera     enabled: yes     state: restarted   - name: Allow
 Caldera port via UFW (if available)    ufw :     rule: allow     port: " {{ cal
dera _ port }}"     proto: tcp    when: ansible_facts [' os_family '] == "Debian
"   - name: Wait until Caldera responds    wait_for :     host: " {{ ansible _de
fault_ ipv4.address }}"     port: " {{ caldera _ port }}"     delay: 5     timeo
ut: 120   - name: Confirm HTTP response from Caldera    uri :     url: "http:/ /
{{ ansible _default_ ipv4.address }}:{{ caldera _ port }}"     status_code : 200
    register: http_check    retries : 10    delay: 5    until: http_ check.statu
s == 200 After running the above , the Caldera server should be up and listening
 on port 8888 on the Kali machine. You can verify on the Kali VM:  sudo  systemc
tl status caldera (should show it active ), or try accessing the Caldera web int
erface via a browser at  http://10.10.0.10:8888 (adjust to the Kali IP). Caldera
’s default credentials are usually  admin:admin  (you can change these in Cald
era after first login). At this point, no agents are connected yet – we will d
eploy " Sandcat " agents to targets later to simulate the adversary footholds.  
Figure 9 : install_caldera_server.yml execution.  SIEM  Server  –  Install  Wa
zuh  Manager  and  Elastic  Stack  (SIEM- Node) On the SIEM-Node (Ubuntu 22.04 /
24.04.2 ), we set up the Wazuh manager and the ELK stack components. This includ
es:  -  Wazuh  Manager  –  core  server  that  analyzes  data  from  agents  a
nd  raises  alerts.  -  Filebeat  – beats agent to forward Wazuh alerts to Log
stash. - Logstash – to receive and process alerts from Filebeat ,  and  index 
 them  into  Elasticsearch.  -  Elasticsearch  –  datastore  for  logs  and  a
lerts.  -  Kibana  – front-end web UI for searching data; we will install the 
Wazuh Kibana plugin to get a dedicated UI for Wazuh . We will use the official W
azuh apt repository for Wazuh Manager (and its dependencies) and download the  E
lastic  Stack  components  (version  7.17.10  in  this  scenario,  which  is  co
mpatible  with  Wazuh  4.x) as .deb packages to install. We also enable the File
beat  Wazuh module (which knows how to read Wazuh alert JSON) and configure File
beat to send data to Logstash instead of directly to Elasticsearch. Finally, we 
install the Wazuh app plugin into Kibana.  install_wazuh_manager.yml install_waz
uh_manager.yml Filename: (Playbook  for  Wazuh server  and  ELK setup) - hosts: 
SIEM-Node  become: yes  vars:   wazuh_repo : https://packages.wazuh.com/4.x/apt/
   wazuh_gpg_key : https://packages.wazuh.com/key/GPG-KEY-WAZUH   elasticsearch_
deb : https://artifacts.elastic.co/downloads/elasticsearch/elasticsearch-7.17.9-
amd64.deb   kibana_deb : https://artifacts.elastic.co/downloads/kibana/kibana-7.
17.9-amd64.deb   logstash_deb : https://artifacts.elastic.co/downloads/logstash/
logstash-7.17.9-amd64.deb   filebeat_deb : https://artifacts.elastic.co/download
s/beats/filebeat/filebeat-7.17.9-amd64.deb   wazuh_plugin_url : https://packages
.wazuh.com/4.x/ui/kibana/wazuh_kibana-4.5.3_7.17.9-1.zip   wazuh_plugin_zip : / 
tmp /wazuh_kibana_plugin.zip  tasks:   # Wazuh   - name: Add Wazuh GPG key    ap
t_key :     url: " {{ wazuh _gpg_ key }}"     state: present   - name: Add Wazuh
 APT repository    apt_repository :     repo: "deb {{ wazuh _ repo } } stable ma
in"     state: present   - name: Update APT cache    apt:     update_cache : yes
   - name: Install Wazuh Manager    apt:     name: wazuh -manager     state: pre
sent   # Elasticsearch   - name: Download Elasticsearch    get_url :     url: " 
{{ elasticsearch _ deb }}"     dest : / tmp / elasticsearch.deb     mode: '0644'
   - name: Install Elasticsearch    apt:     deb: / tmp / elasticsearch.deb   - 
name: Enable and start Elasticsearch    service:     name: elasticsearch     ena
bled: yes     state: started   # Kibana   - name: Download Kibana    get_url :  
   url: " {{ kibana _ deb }}"     dest : / tmp / kibana.deb     mode: '0644'   -
 name: Install Kibana    apt:     deb: / tmp / kibana.deb   - name: Enable and s
tart Kibana    service:     name: kibana     enabled: yes     state: started   -
 name: Download Wazuh Kibana plugin    get_url :     url: " {{ wazuh _plugin_ ur
l }}"     dest : " {{ wazuh _plugin_ zip }}"     mode: '0644'   - name: Install 
Wazuh Kibana plugin    shell: "/ usr /share/ kibana /bin/ kibana -plugin install
 file:/ /{{ wazuh _plugin_ zip }}"    args :     creates: / usr /share/ kibana /
plugins/ wazuh    notify: Restart Kibana   # Logstash   - name: Download Logstas
h    get_url :     url: " {{ logstash _ deb }}"     dest : / tmp / logstash.deb 
    mode: '0644'   - name: Install Logstash    apt:     deb: / tmp / logstash.de
b   - name: Configure Logstash pipeline    copy:     dest : / etc / logstash / c
onf.d / wazuh.conf     content: |      input {       beats {        port =&gt; 5
044        codec =&gt; " json _lines "       }      }      output {       elasti
csearch {        hosts =&gt; ["localhost:9200"]        index =&gt; "wazuh-alerts
-4.x-%{+YYYY.MM.dd}"       }      }    notify: Restart Logstash   - name: Enable
 and start Logstash    service:     name: logstash     enabled: yes     state: s
tarted   # Filebeat   - name: Download Filebeat    get_url :     url: " {{ fileb
eat _ deb }}"     dest : / tmp / filebeat.deb     mode: '0644'   - name: Install
 Filebeat    apt:     deb: / tmp / filebeat.deb   - name: Disable Elasticsearch 
output in Filebeat config    replace:     path: / etc / filebeat / filebeat.yml 
    regexp : '^ output.elasticsearch :'     replace : '# output.elasticsearch :'
   - name: Enable Logstash output    replace:     path: / etc / filebeat / fileb
eat.yml     regexp : '^# output.logstash :'     replace: ' output.logstash :'   
- name: Set Logstash host    lineinfile :     path: / etc / filebeat / filebeat.
yml     insertafter : ' output.logstash :'     line: ' hosts : ["localhost:5044"
]'   - name: Enable and start Filebeat    service:     name: filebeat     enable
d: yes     state: started  handlers:   - name: Restart Kibana    service:     na
me: kibana     state: restarted   - name: Restart Logstash    service:     name:
 logstash      state: restarted curl curl http://localhost:9200 http://localhost
:9200 This  playbook  installs  all  components  on  the  SIEM-Node.  Once  comp
lete,  verify  the  following   on  the  SIEM-Node machine: - Elas ticsearch  is
 running and reachable on port 9200. For example, run –  it  should  return  c
luster  information  (name,  status,  version,  etc.).  -  Kibana   is  running 
 on  port  5601.  You  should  be  able  to  access  http://172.25.0.50:5601  fr
om  a  browser. netstat  - netstat  - tupan  |  grep  5044 tupan  |  grep  5044 
The Kibana UI should load (this may take a couple of minutes on first start). Lo
g in (if prompted; default Kibana setup might not require auth by default for El
astic 7.x). Navigate to the Kibana sidebar – you should see a “ Wazuh ”  a
pp icon (under “SIEM” or in the main menu). This confirms the W azuh Kibana 
 plugin loaded successf ully. - Logstash  is running and listening on port 5044 
(you can check or  Logstash  logs  to  confirm).  -  Filebeat  is  running  and 
 has  the  Wazuh  module /var/ossec/logs/alerts/alerts.json /var/ossec/logs/aler
ts/alerts.json enabled.  Initially,  it  might  not  send  anything  until  Wazu
h  manager  generates  an  alert.  We  configured Filebeat  to  read  Wazuh  ale
rt  logs  (by  default  from ship them to Logstash. wazuh.conf  )  that  listens
  for  JSON  alerts named  wazuh-alerts-4.x- YYYY.MM.DD wazuh.conf  )  that  lis
tens  for  JSON  alerts named  wazuh-alerts-4.x- YYYY.MM.DD The configuration ab
ove creates a Logstash pipeline ( Filebeat  and  indexes  them  into  Elasticsea
rch  indices )  and from .  We rely on the Wazuh index template to be loaded for
 proper mappings (the Wazuh Kibana plugin usually takes care of this, but if not
, one can load the template JSON via Elasticsearch API). With Kibana and the Waz
uh app installed, these indices will be recognized and used by the Wazuh app int
erface for showing alerts and managing agents. wazuh-manager wazuh-manager At  t
his  stage,  the  Wazuh  Manager  is  installed  but  not  yet  receiving  data 
 from  any  agents  (since  we  have  systemctl  status  wazuh- manager systemct
l  status  wazuh- manager not  installed  any  agents  on  endpoints).  The  Waz
uh  manager’s  service  ( )  should  be  running  (check  with ) .  It  includ
es  an  internal  Authd  service listening on port 1515/TCP for agent registrati
on and uses port 1514/UDP for receiving agent event data. We will leverage these
 in the next steps when deploying the agents.  Figure 10 : install_ wazuh_manage
r .yml execution.  Windows  Domain  Controller  –  Active  Directory  Setup  (
 DomainController ) redtrace.local redtrace.local Next,  we  configure  the  Dom
ain  Controller  VM.  We  will  promote  the  Windows  Server  2019  instance  t
o  be an  Active  Directory  Domain  Services  (AD  DS)  controller  for  a  new
  forest / domain  named . We also ensure the machine has the Wazuh agent and Sy
smon (though in our sequence, we will install those via a later step alongside t
he file server – it's mentioned here for completeness). Install-ADDSForest Ins
tall-ADDSForest The promotion to domain controller involves installing the AD DS
 server role and then running the PowerShell  command  to  create  a  new  domai
n.  This  will  automatically configure DNS for the domain and reboot the server
 upon completion. We’ll use Ansible to perform these steps unattended, specify
ing a Safe Mode Administrator password (for AD restore, etc.) – in this lab we
 use a sample password `"P@ssw0rd!" (you should choose a secure one in productio
n).    Filename: promote.ps1 (script for  AD  Domain  Controller setup)    Insta
ll- WindowsFeature -Name AD-Domain-Services - IncludeManagementTools    Install-
 ADDSForest `   - DomainName " redtrace.local " `   - DomainNetbiosName "REDTRAC
E" `   - SafeModeAdministratorPassword ( ConvertTo-SecureString "P@ssw0rd!" - As
PlainText -Force) `   - InstallDns `   -Force    Filename: domain .ps1 (script f
or  AD  Domain  Controller setup)  Import-Module ActiveDirectory  Set- ADAccount
Password `   -Identity "Administrator" `   - NewPassword ( ConvertTo-SecureStrin
g "P@ssw0rd!" - AsPlainText -Force) `   -Reset    Install-ADDSForest Install-ADD
SForest This  will  trigger  the  AD  installation.  Note:  The  server  will  r
eboot  automatically  as  part  of  the  domain  promotion  process  (the comman
d  will  schedule  a  reboot  when  finished).  After this step, give the Domain
Controller a few minutes to come back online as the new domain controller for  r
edtrace.local .  The  local  Administrator  account  becomes  the  domain  Admin
istrator.  For  simplicity, we will use the built-in Administrator for domain ad
min tasks in this scenario. (In a real environment, you might create dedicated d
omain user accounts, but that’s optional for our simulation.) /etc/hosts /etc/
hosts Once the DomainController is up, it should be functioning as a DNS server 
for the domain as well. Ensure that other domain-joined hosts (like the FileServ
er we’ll configure next) point to this DC for DNS (the  KYPO  environment  may
  handle  this  automatically  if  the  network  is  closed;  if  not,  we  migh
t  need  to  set  the  DNS  IP  on  the  FileServer  to  172.25.0.40  or  add  a
n entry  on  the  Linux  host  for " redtrace.local "). For our purposes, it’s
 enough that the domain join and name resolution within the network work via the
 DC .  Windows  File  Server  –  Join  Domain  and  System  Prep  (FileServer-
 01) The FileServer -01 is a Windows Server 2019 machine that we will join to th
e newly created redtrace.local  domain. This will allow us to simulate lateral m
ovement using domain credentials and group policy effects if needed. We also int
end to install the Wazuh agent and Sysmon on this host (as well as on the Domain
Controller ) to monitor them.  win_domain_membership win_domain_membership Domai
n  Join:  We  can  automate  domain  joining  using  the  Ansible module. This  
requires  the  domain  name  and  credentials  of  a  domain  admin.  We  will  
use  the  domain’s domain_admin_pass domain_admin_pass Administrator account (
username “Administrator”) and the password we set for the DomainController
s admin (which, following the above, is the password you set for the local Admi
nistrator when creating  the VM, since after promotion that becomes the domain a
dmin password; if you started with a known password for the Windows image’s Ad
ministrator, it remains the admin password unless changed). In our  example,  we
  assume  Administrator  and  a  password  defined  in  an  Ansible  variable . 
 Provide  the  actual  Administrator  password  of  your  DomainController  here
. The  domain join  will cause the  FileServer to  reboot upon success. Filename
: windows_server_setup.ps1 (Script  for  Windows  server  domain join)  # Variab
les $ domainName = " redtrace.local " $ dcAddress = "172.25.0.40" Disable- NetAd
apter -Name "Ethernet" - Confirm:$ false Set- DnsClientServerAddress - Interface
Alias "Ethernet 2" - ServerAddresses ($ dcAddress ) # Display DNS config Write-H
ost "` nCurrent DNS server per interface:" - ForegroundColor Cyan Get- DnsClient
ServerAddress | Format-Table InterfaceAlias , ServerAddresses # Flush DNS cache 
Write-Host "` nFlushing DNS resolver cache..." - ForegroundColor Cyan ipconfig /
 flushdns | Out-Null # Check connectivity to Domain Controller Write-Host "` nTe
sting connectivity to DC (port 389)... " - ForegroundColor Cyan $ping = Test- Ne
tConnection - ComputerName  redtrace.local -Port 389 if (-not $ ping.TcpTestSucc
eeded ) {   Write-Host "Unable to connect to redtrace.local on port 389. Abortin
g." - ForegroundColor Red   exit 1 } # Prompt for domain credentials and join Wr
ite-Host "` nPlease enter domain credentials to join '$ domainName '" - Foregrou
ndColor Cyan try {   Add-Computer - DomainName $ domainName -Credential (Get-Cre
dential) -Restart } catch {   Write-Host "Failed to join the domain: $_" - Foreg
roundColor Red   exit 1 } # Variables $ domainName = " redtrace.local " $ dcAddr
ess = "172.25.0.40" Disable- NetAdapter -Name "Ethernet" - Confirm:$ false Set- 
DnsClientServerAddress - InterfaceAlias "Ethernet 2" - ServerAddresses ($ dcAddr
ess ) # Display DNS config Write-Host "` nCurrent DNS server per interface:" - F
oregroundColor Cyan Get- DnsClientServerAddress | Format-Table InterfaceAlias , 
ServerAddresses # Flush DNS cache Write-Host "` nFlushing DNS resolver cache..."
 - ForegroundColor Cyan ipconfig / flushdns | Out-Null # Check connectivity to D
omain Controller Write-Host "` nTesting connectivity to DC (port 389)... " - For
egroundColor Cyan $ping = Test- NetConnection - ComputerName  redtrace.local -Po
rt 389 if (-not $ ping.TcpTestSucceeded ) {   Write-Host "Unable to connect to r
edtrace.local on port 389. Aborting." - ForegroundColor Red   exit 1 } # Prompt 
for domain credentials and join Write-Host "` nPlease enter domain credentials t
o join '$ domainName '" - ForegroundColor Cyan try {   Add-Computer - DomainName
 $ domainName -Credential (Get-Credential) -Restart } catch {   Write-Host "Fail
ed to join the domain: $_" - ForegroundColor Red   exit 1 } Run this play after 
the DomainController is fully operational. The FileServer will reboot and come b
ack  as a member of redtrace.local  domain. You can log in thereafter using doma
in credentials (e.g., REDTRACE\Administrator with the domain admin password) or 
the local credentials if needed (though local creds might be disabled or changed
 after join, domain admin will work).  Deploy  Wazuh  Agents  on  Endpoints  (Li
nux  &amp;  Windows) With the SIEM ( Wazuh ) ready and the network configured, t
he final step is to deploy Wazuh agents on the target machines (WebServer-01, Fi
leServer-01, and DomainController ). The agents will collect logs and  send  the
m  to  the  Wazuh  manager  (SIEM-Node).  We  will  also  deploy  Sysmon  on  th
e  Windows  hosts to augment the log data with detailed OS-level events (which W
azuh can capture from the Windows Event Log). agent- auth agent- auth Linux  Age
nt  (WebServer-01):  We  install  the  Wazuh  agent  via  the  Wazuh  apt  repos
itory  (added  earlier on the SIEM node; we can add it to the Ubuntu web server 
as well). After installation, we need to configure  the  agent  to  point  to  t
he  manager’s  IP  and  then  register  the  agent  with  the  manager.  Wazuh
  provides  an  agent  enrollment  mechanism.  Here,  we  use  the utility  to  
register  the  agent with the  manager.  By  default,  the  Wazuh  manager’s A
uthd  service  (on  port  1515)  will  accept  registration agent-auth  -m  &lt;
manager_ip&gt;  -A  &lt;agent_name&gt; agent-auth  -m  &lt;manager_ip&gt;  -A  &
lt;agent_name&gt; requests  without  a  pre-shared  key  (since  Wazuh  4.x  aut
o-enrollment  is  enabled  by  default).  We  simply run install_wazuh_agent_lin
ux.yml install_wazuh_agent_linux.yml playbook  below  automates this  for the  L
inux host. Filename: server) on  the  client  to  get  it  enrolled.  Our (Playb
ook  for  installing  Wazuh  agent  on  Ubuntu  web - name: Install and configur
e Wazuh agent on Ubuntu  hosts: WebServer-01  become: yes  vars:   wazuh_manager
_ip : "172.25. 0.50"    # SIEM node IP   agent_name : "Ubuntu- WebServer "     #
 Custom agent name  tasks:   - name: Add Wazuh GPG key    apt_key :     url: "ht
tps://packages.wazuh.com/key/GPG-KEY-WAZUH"     state: present   - name: Add Waz
uh APT repository    apt_repository :     repo: "deb https://packages.wazuh.com/
4.x/apt/ stable main"     filename: wazuh     state: present   - name: Update ap
t cache    apt:     update_cache : yes     cache_valid_time : 3600   - name: Ins
tall Wazuh agent    apt:     name: wazuh -agent     state: present   - name: Con
figure manager IP in agent config    replace:     path: /var/ ossec / etc / osse
c.conf     regexp : '&lt;address &gt;.* &lt;/address&gt;'     replace: "&lt;addr
ess &gt;{{ wazuh _manager_ ip }}&lt; /address&gt;"   - name: Set custom agent na
me (optional)    replace:     path: /var/ ossec / etc / ossec.conf     regexp : 
'&lt; agent_name &gt;.* &lt;/ agent_name &gt;'     replace: "&lt; agent_name &gt
;{{ agent _ name }}&lt; / agent_name &gt;"   - name: Register agent with Wazuh m
anager    shell: &gt;     /var/ ossec /bin/agent-auth -m {{ wazuh _manager_ ip }
 } -p 1515 -A " {{ agent _ name }}"    register: auth_out    failed_when : auth_
out.rc not in [0,1]   - name: Enable and start wazuh -agent service    service: 
    name: wazuh -agent     state: started     enabled: yes  agent- auth agent- a
uth / / This  will  install  and  start  the  Wazuh  agent  on  WebServer-01.  T
he step  will  contact  the var/ossec/logs/ossec.log var/ossec/logs/ossec.log ma
nager  at  172.25.0.50 :1515  an d  register  the  agent.  If  successful,  you 
 should  see  on  the  manager  (in ) a message about a new agent registration a
nd on the agent side a confirmation of successful key negotiation. The agent wil
l then start sending data (heartbeat, system logs, etc.) to the manager on UDP 1
514. manage_agents manage_agents agent-auth  -P  &lt;key&gt; agent-auth  -P  &lt
;key&gt; Note: If the manager had been configured to require a registration pass
word or pre - created keys, the above step might fail. By default, Wazuh 4.x all
ows open registration. If needed,  one  could  generate  an  agent  key  on  the
  manager  (via  the  Wazuh  API  or )  and  use settings for simplicity.   Figu
re 1 1 : install_wazuh _agent_linux .yml execution. Windows  Agents  (FileServer
-01  &amp;  DomainController ):  For  Windows,  Wazuh  provides  an  MSI  instal
ler. We  will  download  the  Wazuh  agent  MSI  (version  4.4.5  in  this  exam
ple)  and  install  it  silently.  We  pass  an  argument  to the MSI to point t
he  agent to the manager IP  ( ADDRESS= 172.25.0.50 ).  We  will  also  install 
Sysmon  to  enhance  logging.  Sysmon  will  be  configured  with  SwiftOnSecuri
ty’s  popular  configuration  to log process creations, network connections, e
tc., to the Windows Event Log, which Wazuh will monitor. ossec.conf ossec.conf T
he tasks below should be run on both Windows hosts (we can target an Ansible gro
up that contains FileServer-01 and DomainController ). They will perform the fol
lowing on each host: - Download the Wazuh agent MSI. - Install the Wazuh agent (
silent mode, pointing to manager IP). - Download Sysmon and  a  standard  Sysmon
  config  XML.  -  Install  Sysmon  as  a  service  with  that  config.  -  Modi
fy  the  Wazuh  agent config ( )  to  ensure  it  captures  the  Sysmon  Event  
Log channel.  install_wazuh_agent_windows. ps1 install_wazuh_agent_windows. ps1 
Filename: Windows  endpoints) ( Script  for  Wazuh  agent  and  Sysmon  on # Cre
ate Temp directory New-Item -Path "C:\Temp" -ItemType Directory -Force | Out-Nul
l # Download Wazuh Agent MSI Invoke- WebRequest -Uri "https://packages.wazuh.com
/4.x/windows/wazuh-agent-4.4.5-1.msi" - OutFile "C:\Temp\wazuh-agent.msi" # Inst
all Wazuh Agent Start-Process - FilePath "msiexec.exe" - ArgumentList "/ i C:\Te
mp\wazuh-agent.msi /q ADDRESS=172.25.0.50" -Wait # Download Sysmon ZIP Invoke- W
ebRequest -Uri "https://download.sysinternals.com/files/Sysmon.zip" - OutFile "C
:\Temp\Sysmon.zip" # Extract Sysmon Expand-Archive -Path "C:\Temp\Sysmon.zip" - 
DestinationPath "C:\Temp\sysmon" -Force # Download Sysmon configuration Invoke- 
WebRequest -Uri "https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config
/master/sysmonconfig-export.xml" - OutFile "C:\Temp\sysmonconfig.xml" # Install 
Sysmon with config Start-Process - FilePath "C:\Temp\sysmon\Sysmon64.exe" - Argu
mentList '- accepteula - i C:\Temp\sysmonconfig.xml' -Wait # Modify Wazuh agent 
config to enable Sysmon event channel $ confPath = "C:\Program Files (x 86)\ oss
ec -agent\ ossec.conf " $line = '&lt;localfile&gt;&lt;log_format&gt;eventchannel
&lt;/log_format&gt;&lt;location&gt;Microsoft-Windows-Sysmon/Operational&lt;/loca
tion&gt;&lt;/localfile&gt;' if (( Get-Content $ confPath ) - notcontains $ line)
 {   (Get-Content $ confPath ) | ForEach -Object {     $_     if ($_ -match '&lt
; localfile &gt; ') {       $line     }   } | Set-Content $ confPath } agent-aut
h.exe agent-auth.exe Once the above tasks run on both Windows hosts, they will e
ach have: - Wazuh agent installed and (if the manager is allowing auto-enrollmen
t) likely already attempting to register with the manager. Because  we  passed  
the  manager  address  in  the  installer,  the  agent  knows  where  to  connec
t.  However , by default, Windows agents do not auto-register without a key in W
azuh 4.x unless the manager is in open mode. If the agent does not appear in the
 Wazuh console automatically, we may need to register it.  You  have  two  main 
 options:  1.  Manual  enrollment  via  Wazuh  UI:  Open  the  Wazuh  app  in  K
ibana  on the SIEM-Node. Go to Management  -&gt;  Agents , and add a new agent f
or each Windows host (specify their  names).  This  will  generate  a  one-time 
 registration  key.  Then,  on  the  Windows  host,  run  the  Agent  Setup  pro
gram  (installed  with  the  agent)  or  run with  that  key  to  register.  For
 example,  on  the  FileServer,  you  could  run  in  an  Administrator  command
  prompt:  \"C:\\Program example,  on  the  FileServer,  you  could  run  in  an
  Administrator  command  prompt:  \"C:\\Program Files  (x 86)\\ ossec -agent\\a
gent-auth.exe\ "  -m  172.25.0.50  -A  FileServer-01  - P win_shell win_shell &l
t;key&gt; (substitute the key provided). This will register the agent and start 
communication. 2. Open enrollment:  Configure  the  Wazuh  manager  to  allow  a
ny  agent  with  the  correct  address  to  auto-register. By  default,  the  ma
nager’s  ossec.conf  allows  agent-auth  requests  without  a  pre-shared  key
,  so simply  running  agent-auth.exe  -m  172.25.0.50  on  the  Windows  host  
might  work.  In  our  lab,  since we  already  used  the  Linux  agent -auth  s
uccessfully  without  a  key,  the  same  should  work  on agent-auth.exe agent-
auth.exe Windows.  You  could  invoke  this  via  Ansible  as  well  (e.g. ,  a 
),  but  it  may  require  adjusting  the  path  or environment. task  running F
or simplicity, using the Wazuh Kibana UI to finalize Windows agent enrollment is
 often easiest in a training  scenario  –  it  allows  students  to  see  the 
 agent  registration  process.  There  should  be  no  gap  in instruction :  if
  you  find  the  Windows  agents  are  not  showing  up  in  the  Wazuh  consol
e,  generate  keys  in the UI and run the provided command on the Windows hosts 
to register them.  Microsoft-Windows-Sysmon/Operational Microsoft-Windows-Sysmon
/Operational Sysmon  is  installed  as  a  service  on  each  Windows  host.  It
  will  log  events  (like  process  creation,  network  connections,  etc.)  to
 event  log.  We modified  the  Wazuh  agent  config  to  collect  that  log  ch
annel,  so  these  events  will  be  forwarded  to Wazuh manager and become part
 of the security monitoring.  The  Wazuh  agent  services  on  Windows  should  
be  running  (they  start  automatically  after Wazuh Agent Wazuh Agent agent_co
ntrol.exe agent_control.exe installation).  You  can  verify  on  each  Windows 
 host  that  the  agent  is  running  by  checking  Services ( service  name app
. )  or  using or  the  Agent  menu  in  the  Wazuh  Verification  and  Next  St
eps At  this  point,  the  Operation  RedTrace  environment  should  be  fully  
deployed.  Perform  the  following verification steps to ensure everything is wo
rking as expected:  Wazuh  Manager  and  Agents:  In the Kibana Wazuh app (on SI
EM-Node at http://172.25.0.50:5601 /var/ossec/bin/ossec-logtest /var/ossec/bin/o
ssec-logtest ), navigate to the Agents section. You should see entries for the L
inux web server and the Windows hosts. They might initially appear as disconnect
ed or pending if not registered; ensure they become Active (green status). If no
t, use the enrollment steps described above to register any missing agents. Once
 active, each agent will start sending data. You can test an alert by, for examp
le, on the SIEM-Node running  (to generate a test alert), or triggering a known 
event. An easy test is on a Windows agent, run a command that triggers Sysmon (l
ike opening a command prompt or creating a file) and then check Kibana &gt; Disc
over or Wazuh app Alerts to see if any logs from Sysmon are indexed.  10.10.0.10
:8888 10.10.0.10:8888 Caldera  Access:  A ccess  the  Caldera  web  interface  o
n  the  Kali  machine at  http://172.25.0.10:8888 . Log in (default creds: admin
 / admin). Make sure the Caldera server is running properly. At this time, no Ca
ldera agents (called " Sandcats ") are deployed on targets yet. To simulate the 
attack, you will need to deploy the Caldera agent on one or more targets. Calder
a can generate payloads for various platforms. For instance, you can go to Agent
s &gt;  \"Deploy\" within Caldera to generate a Windows payload (PowerShell or E
XE) for the FileServer , and a Linux payload (bash or ELF) for the WebServer . E
xecute those payloads on the respective machines (this can be done manually or v
ia some scripted method) to establish a callback to Caldera. Once the Sandcat ag
ents check in, they will appear in Caldera’s interface as new agents.  Adversa
ry  Simulation:  With  agents  in  place,  you  can  now  run  a  predefined  op
eration  in  Caldera that emulates the APT “ RedTrace ” actions. Ensure to m
ap the Caldera agents to the appropriate platforms (one agent on Windows, one on
 Linux). The scenario likely involves steps like initial compromise on the web s
erver, dumping credentials, moving laterally to the file server, etc., using Cal
dera abilities. Launch the operation in Caldera and monitor its progress.  Monit
oring  and  Detection:  While the Caldera operation is running, switch to the Wa
zuh app (Kibana) and observe the alerts being generated. Wazuh , with its out-of
-the-box rules (and the Sysmon events), should catch several malicious activitie
s. For example, creation of a new user (if simulated), suspicious PowerShell exe
cution, modifications to the registry, etc., depending on what Caldera does. You
 may need to adjust Wazuh rules or add custom rules to tag certain behaviors (th
e scenario description mentions custom detection rule tuning – for instance, d
etecting the specific techniques used by the RedTrace adversary).  wazuh-alerts-
4.x- * wazuh-alerts-4.x- * ELK  Kibana  Discover:  You  can  also  use  the  Kib
ana  Discover  tab  to  query  the  raw  indices  (e.g., )  for  events  if  nee
ded. By  the  end  of  the  exercise,  you  should  have  executed  a  realistic
  cyber  attack  simulation  and  collected  an audit trail of detection alerts.
 Trainees can analyze which actions were detected by Wazuh and which were missed
, correlating them with MITRE ATT&amp;CK techniques (Caldera will label the tech
niques used). This provides insight into defensive gaps and improvements. Conclu
sion In this guide, we deployed the Operation RedTrace – KYPO Edition scenario
 from scratch, using automation to configure a multi-machine cyber range environ
ment. We set up a Kali-based Red Team server with MITRE Caldera, a Ubuntu-based 
SIEM with Wazuh and ELK, and a Windows domain environment with a Domain Controll
er and a member server, both instrumented with Wazuh agents and Sysmon. Each ste
p was detailed to ensure reproducibility and accuracy within the KYPO platform. 
 By following this guide, an instructor or learner can recreate the scenario rel
iably and proceed to conduct the Red vs Blue team exercise. The  environment  is
  now  ready  for  use:  launch  the  Caldera  operations  to  emulate  the  Red
Trace  APT,  and use the Wazuh SIEM to detect and investigate the malicious acti
vities. Good luck, and enjoy the hands- on experience of this purple team exerci
se! 
