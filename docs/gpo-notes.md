# Lab Group Policy notes

Apply these settings on DC01 with Group Policy Management. Link the objects to the lab OUs, not to a production domain. These are lab values, not a client baseline.

## BitLocker recovery in AD

Create a GPO named `Lab-BitLocker-AD-Backup` and link it to `OU=Lab Computers,DC=lab,DC=local`.

| Setting | Path | Lab value |
| --- | --- | --- |
| Store BitLocker recovery information in AD DS | Computer Configuration, Policies, Administrative Templates, Windows Components, BitLocker Drive Encryption, Operating System Drives | Enabled, "Require BitLocker backup to AD DS" and "Recovery password" |
| Choose how BitLocker-protected operating system drives can be recovered | Same path | Enabled, allow 48-digit recovery password, do not store the key as a file on the PC |

After a new protector is added, confirm a recovery object exists with [scripts/Get-BitLockerStatus.ps1](../scripts/Get-BitLockerStatus.ps1) `-CheckAdBackup`. Do not copy recovery passwords into tickets.

## Remote Desktop

Create a GPO named `Lab-RDP` and link it to `OU=Lab Computers,DC=lab,DC=local`.

| Setting | Path | Lab value |
| --- | --- | --- |
| Allow users to connect remotely by using Remote Desktop Services | Computer Configuration, Policies, Administrative Templates, Windows Components, Remote Desktop Services, Remote Desktop Session Host, Connections | Enabled |
| Require user authentication for remote connections by using Network Level Authentication | Same path, Security | Enabled |
| Windows Defender Firewall, inbound Remote Desktop | Computer Configuration, Policies, Windows Settings, Security Settings, Windows Defender Firewall with Advanced Security | Allow TCP 3389 from the lab subnet |
| Remote Desktop Users | Computer Configuration, Preferences or Restricted Groups | Add `LAB\labuser` if that account should open an RDP session |

Local enablement without GPO is covered in [kb/remote-desktop.md](../kb/remote-desktop.md) and [scripts/Test-RdpAccess.ps1](../scripts/Test-RdpAccess.ps1).

## Password and lock screen (Default Domain Policy or a lab GPO)

| Setting | Lab value |
| --- | --- |
| Minimum password length | 12 |
| Password must meet complexity requirements | Enabled |
| Maximum password age | 0 days (lab accounts also use PasswordNeverExpires) |
| Interactive logon, machine inactivity limit | 900 seconds |

Keep lab passwords out of this repository and out of ticket text.
