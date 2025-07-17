# Operation RedTrace – Training Exercises

This file outlines optional hands-on tasks for participants after deploying the lab environment. The exercises draw inspiration from the [`cyberrangecz/library-junior-hacker`](https://github.com/cyberrangecz/library-junior-hacker) project but are designed specifically for the RedTrace scenario.

## 1. Launching a Caldera Operation

### Prerequisites
* **audit-control-01** (Kali) is running and the Caldera service is installed.
* At least one agent has been deployed to the Windows File Server.

### Steps
1. Open the Kali VM and browse to `http://172.25.0.10:8888`.
2. Log in using `admin:admin` – see `screenshots/05_after_install_caldera_server.png`.
3. From the sidebar choose **Operations** → **New**.
4. Enter a name such as *Test Operation*, select the "Sandcat" agent profile,
   choose **Windows File Server** as the target group and click **Run**.

### Expected Output
The operation page shows each phase marked as **completed** once the agent
checks in.
`screenshots/05_after_install_caldera_server.png` illustrates the Caldera UI.

## 2. Detecting the Attack with Wazuh

### Prerequisites
* The RedTrace operation from Exercise 1 has been executed.
* Wazuh manager is accessible on **siem-node**.

### Steps
1. Switch to the **siem-node** VM (`screenshots/21_machines.png`).
2. Browse to `http://172.25.0.50:5601` and log in to Kibana.
3. Open the **Wazuh** app and select **Security Events**.
4. Filter by the File Server IP `172.25.0.30`.

### Expected Output
Alerts appear that reference the Caldera activity, such as suspicious PowerShell
usage. The interface is similar to `screenshots/07_after_install_wazuh_manager.png`.

## 3. Analyzing Log Events

### Prerequisites
* At least one alert is visible in the Wazuh dashboard from Exercise 2.

### Steps
1. From any alert entry click **View event** to open the raw log data.
2. Note the rule name and description that triggered the alert.
3. Compare the timestamp with the Caldera operation timeline.

### Expected Output
The event detail view exposes the JSON log with a matching rule ID. Use this to
confirm the activity. Reference `screenshots/07_after_install_wazuh_manager.png`
for how the alert screen looks.

## 4. Exploring Lateral Movement

### Prerequisites
* Credentials from Exercise 1 are available.
* Administrative access to **fileserver-01**.

### Steps
1. On the file server open **Command Prompt** as administrator.
2. Execute `psexec \\<target> cmd` using the obtained credentials.
3. Optionally run the Caldera lateral movement ability instead.
4. Monitor Wazuh for alerts about remote service creation.

### Expected Output
Successful execution opens a shell on the target host and Wazuh logs a remote
execution alert. See `screenshots/30_file_server_active_directory.png` for the
file server context.

## 5. Cleanup and Reflection

### Prerequisites
* The RedTrace operation has finished or was stopped.

### Steps
1. In Caldera open the running operation and click **Stop**.
2. Remove the dropped agent on the File Server and delete any generated files.
3. Review the Wazuh alerts from the previous exercises.

### Expected Output
Caldera displays the operation as **stopped** and no further agent check‑ins
occur. Use the results to refine detection rules. Example environment snapshot:
`screenshots/33_domain_controller_snapshots.png`.

These exercises provide a starting point for exploring attacker and defender workflows. Feel free to expand on them or create your own scenarios using the provided infrastructure.

For a full APT simulation walkthrough, see `advanced-exercises.md`.
