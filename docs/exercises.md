# Operation RedTrace – Training Exercises

This file outlines optional hands-on tasks for participants after deploying the lab environment. The exercises draw inspiration from the [`cyberrangecz/library-junior-hacker`](https://github.com/cyberrangecz/library-junior-hacker) project but are designed specifically for the RedTrace scenario.

## 1. Launching a Caldera Operation

1. Open the **Audit-Control-01** Kali VM and browse to `http://172.25.0.10:8888`.
2. Log in with the default credentials `admin:admin` (see `screenshots/05_after_install_caldera_server.png`).
3. From the sidebar choose **Operations** → **New**.
4. Enter a name such as *Test Operation* and select the "Sandcat" agent profile.
5. Choose **Windows File Server** as the target group and click **Run**.
6. Watch the operation stages complete as the agent checks in.

## 2. Detecting the Attack with Wazuh

1. Switch to the **SIEM-Node** VM running Wazuh (`screenshots/21_machines.png`).
2. Navigate to `http://172.25.0.50:5601` and log in to Kibana.
3. Open the **Wazuh** app and select **Security Events** from the menu.
4. Filter by the File Server IP (`172.25.0.30`).
5. Locate alerts referencing the Caldera activity, e.g. suspicious PowerShell usage.

## 3. Analyzing Log Events

1. From an alert detail page, click **View event** to open the raw log entry.
2. Note the rule name and its description that triggered the alert.
3. Compare the timestamp with the operation steps from Caldera to confirm correlation.

## 4. Exploring Lateral Movement

1. On the Windows File Server, launch a command prompt as an administrator.
2. Attempt lateral movement with `psexec \\<target> cmd` using the dumped credentials.
3. Alternatively, run Caldera's lateral movement ability from the operation view.
4. Check Wazuh for new alerts about remote service creation or authentication failures.

## 5. Cleanup and Reflection

1. In Caldera, open the running operation and click **Stop**.
2. Remove the dropped agent on the File Server and delete any generated files.
3. Review the Wazuh alerts and note which rules were most helpful.
4. Consider tuning or adding rules to improve future detections.

These exercises provide a starting point for exploring attacker and defender workflows. Feel free to expand on them or create your own scenarios using the provided infrastructure.

For a full APT simulation walkthrough, see `advanced-exercises.md`.
