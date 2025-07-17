# Advanced Exercises

## Exercise 1: Launching the RedTrace Attack Simulation (Red Team)

### Challenge Description
You are a Red Team operator tasked with emulating an advanced persistent threat
(APT) attack against the organisation’s network.  The APT group “RedTrace” has
been targeting the company’s vulnerable web server as an initial foothold, then
aiming to move laterally to a file server.  In this exercise you will launch a
multi‑stage attack using the MITRE Caldera platform to compromise the web
server and expand access within the network.  This provides an opportunity to
assess how well security monitoring can detect such activity.

### Tasks
* Deploy Caldera agents on **webserver-01** and **fileserver-01** using the
  provided Sandcat payloads.
* Launch the predefined RedTrace operation that carries out initial compromise,
  credential dumping and lateral movement.
* Monitor the operation in Caldera and note the actions executed on each host.

### Technical Guidance
1. Access **audit-control-01** (Kali) and ensure the Caldera service is running
   with `sudo systemctl status caldera`.
2. Open Caldera at `http://172.25.0.10:8888` and log in with `admin:admin`.
3. Generate Linux and Windows agent payloads from the **Agents → Deploy**
   section and run them on the respective hosts.
4. Confirm the agents check in and then start the operation from the
   **Operations** page, selecting the RedTrace adversary profile.

### Student-Level Answers
After running the deployment commands, the Caldera dashboard showed new agents
for both the Linux web server and Windows file server.  Executing the RedTrace
operation initiated a sequence of malicious actions such as privilege
escalation, lateral movement and credential harvesting.  A new administrator
account was created on the file server and credentials were dumped using
Mimikatz, demonstrating a full compromise path across the environment.

### Learning Objectives
* Practise using an adversary emulation platform to simulate a realistic attack
  chain.
* Understand how an attacker can pivot from an initial foothold to lateral
  movement and data theft using MITRE ATT&CK techniques.
* Prepare for the detection phase by knowing what actions were executed.

### ENISA ECSF Skills Mapped
* **Penetration Tester (Profile 12)** – planning and executing red-team
  operations to evaluate security controls.
* **Cyber Threat Intelligence Specialist (Profile 4)** – applying knowledge of
  APT tactics and techniques while simulating a real threat.

#### Starting State
* Caldera is running on **audit-control-01** (`screenshots/05_after_install_caldera_server.png`).
* Web and file servers are reachable over the network.

#### Steps
1. Generate Sandcat payloads for Linux and Windows via **Agents → Deploy**.
2. Execute the payloads on **webserver-01** and **fileserver-01**.
3. Start the RedTrace operation from the **Operations** page.

#### Expected Output
Both agents appear online and the operation stages succeed as shown in the
Caldera dashboard.

## Exercise 2: Detecting and Analysing Malicious Activity (Blue Team)

### Challenge Description
Switching to the defender’s perspective, you must detect and investigate the
RedTrace activities using Wazuh.  The SIEM collects logs from all hosts and
generates alerts whenever suspicious behaviour occurs.

### Tasks
* Access the Wazuh web console on **siem-node** and review incoming alerts.
* Identify at least two malicious activities detected on the web and file
  servers.
* Investigate one alert in depth to determine what happened and whether it was
  successful.
* Note any attacker actions that went undetected and suggest improvements.

### Technical Guidance
1. Open Kibana at `http://172.25.0.50:5601` and launch the **Wazuh** app.
2. View real-time alerts in the **Security Events** section.  Filter by host or
   severity as required.
3. Click an alert to inspect the detailed event data and correlate with the
   operation timeline.

### Student-Level Answers
Alerts appeared for privilege escalation attempts on the Linux web server and
for new administrator account creation on the Windows file server.  Another
alert indicated suspicious PowerShell usage consistent with credential dumping.
Examining the event details confirmed the timestamps and processes matched the
RedTrace operation.  Data exfiltration from the web server did not trigger a
specific alert, highlighting a gap in current detection rules.

### Learning Objectives
* Gain proficiency in using Wazuh to monitor and analyse security events during
  an attack.
* Learn to interpret alert data and correlate it with adversary tactics.
* Assess detection coverage and identify areas for improving monitoring.

### ENISA ECSF Skills Mapped
* **Cyber Incident Responder (Profile 2)** – monitoring security state and
  managing detection of an ongoing attack.
* **Digital Forensics Investigator (Profile 11)** – investigating event logs to
  understand attacker actions.

#### Starting State
* The RedTrace operation from Exercise 1 has run.
* Wazuh dashboard is reachable on **siem-node** (`screenshots/07_after_install_wazuh_manager.png`).

#### Steps
1. Open Kibana at `http://172.25.0.50:5601` and select **Wazuh**.
2. Review alerts in **Security Events** and filter by host or severity.
3. Inspect an alert and correlate it with the operation timeline.

#### Expected Output
You should see alerts for privilege escalation and new account creation related
to the RedTrace activity.

## Exercise 3: Identifying Sensitive Data at Risk (Impact Analysis)

### Challenge Description
Following the breach, determine what personal data was exposed.  Locate files on
the compromised hosts that contain customer or employee information and verify
whether those files were accessed by the attacker.

### Tasks
* Search **webserver-01** and **fileserver-01** for files containing personal
  data.
* Identify at least one sensitive file on each system and note its contents.
* Using logs or file timestamps, confirm whether the attacker accessed or
  exfiltrated those files.
* Document the findings and suggest ways to protect that data.

### Technical Guidance
1. On the web server, inspect web content directories and database backups such
   as `/var/www` or `/var/lib/mysql`.
2. On the file server, search common locations (for example `C:\HR` or
   `C:\Finance`) for spreadsheets or documents containing personal data.
3. Review shell history, Windows Event Logs and Wazuh records to see if the
   files were opened or archived during the attack.

### Student-Level Answers
On **webserver-01** a backup file `customers_dump.sql` contained names and
contact details.  Log entries and access times indicated it was downloaded by the
attacker.  On **fileserver-01** the file `Employees_Records.xlsx` included staff
addresses and national insurance numbers and was added to an archive created by
the attacker.  Another customer list on the file server was not accessed.  Both
compromised files contain personal data requiring breach notification under
regulations such as GDPR.

### Learning Objectives
* Practise locating files that contain personal or sensitive information.
* Confirm whether sensitive data was compromised during an incident.
* Develop recommendations to better protect and monitor high-value data.

### ENISA ECSF Skills Mapped
* **Digital Forensics Investigator (Profile 11)** – examining file systems and
  logs to determine if sensitive data was compromised.
* **Cyber Legal, Policy & Compliance Officer (Profile 3)** – understanding the
  implications of personal data exposure and related compliance requirements.
* **Cyber Incident Responder (Profile 2)** – assessing impact as part of the
  incident response process.

#### Starting State
* Compromised hosts are still accessible from the previous exercises.

#### Steps
1. Search `/var/www` and similar directories on **webserver-01** for files such
   as backups containing personal data.
2. On **fileserver-01**, check locations like `C:\HR` for spreadsheets.
3. Use Wazuh or local logs to verify if these files were accessed.

#### Expected Output
Identify at least one sensitive file on each host. Logs should confirm whether
the attacker touched those files. An example file search is shown in
`screenshots/29_file_server_transfer_files.png`.

