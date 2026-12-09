# Setup Log — Environment & Project Setup

## 1. WSL Installation
- Checked `wsl -l -v`, found Ubuntu installed as WSL 1.
- Ran `wsl --set-default-version 2`.
- First `wsl --install -d Ubuntu-24.04` failed: Invalid distribution name (stale distro list).
- Fix: ran `wsl --update --web-download` in an Administrator PowerShell window.
- After update, `wsl --list --online` correctly listed Ubuntu-24.04.

## 2. Virtualization Not Enabled
- `wsl --install -d Ubuntu-24.04` failed: HCS_E_HYPERV_NOT_INSTALLED.
- Fix: enabled SVM CPU Virtualization in BIOS (HP, AMD CPU), saved and rebooted.

## 3. Transient DNS Error
- Retry failed once: WININET_E_NAME_NOT_RESOLVED.
- Fix: re-ran the same command; succeeded on second attempt.

## 4. Ubuntu User Setup
- Created Linux user; username mistyped as `chukwuym`.
- Forgot password shortly after.
- Fix: logged in as root (`wsl -d Ubuntu-24.04 -u root`), ran `passwd chukwuym`.

## 5. Docker Installation
- Installed Docker Engine directly in Ubuntu via the official apt repository.
- Typo: `sudo install -m 7555 -d /etc/apt/keyrings` instead of `-m 0755`.
- Fix: ran `sudo chmod 0755 /etc/apt/keyrings`.
- Added user to docker group (`sudo usermod -aG docker $USER`), required terminal restart.
- Verified with `docker --version` and `docker run hello-world`.

## 6. Project Repository Setup
- Created GitHub repo `dsa-capstone-retail-platform2026`.
- Cloned into Ubuntu, built course-suggested folder structure.

## 7. Python Environment
- Python 3.12.3 already installed.
- First `python3 -m venv .venv` failed: ensurepip not available.
- Fix: `sudo apt install -y python3.12-venv`, recreated venv.
- Activated venv, installed requirements.txt (dbt-postgres, sqlalchemy, psycopg2-binary, python-dotenv, pandas) successfully.

## 8. Disk Space Warning
- Noticed low disk space warning mid-install.
- Checked `df -h`: the Ubuntu/WSL filesystem had ~954 GB free — not the issue.
- Root cause: Windows C: drive was 95% full (shared with WSL's virtual disk driver location).
- Fix: freed space via Windows Disk Cleanup (not a WSL/Docker issue).

## 9. VS Code / WSL Terminal Confusion
- VS Code's integrated terminal repeatedly defaulted to PowerShell instead of a bash/WSL shell, especially after reopening the app.
- Symptom: commands like `docker`, `whoami` showed Windows user/paths (`\\wsl.localhost\...`) instead of the Linux environment.
- Fix: used the terminal panel's dropdown (next to the `+` icon) to manually select "Ubuntu-24.04 (WSL)"/bash; confirmed with `whoami` and `pwd` before running Linux-only commands.

## 10. psql Output Pager (`less`)
- Running `\dt schema.*` through `docker exec -it ... psql` sometimes opened the output in a `less` pager, which can be confusing if unfamiliar (looks "stuck").
- Fix: pressed `q` to exit, or avoided it entirely with `psql -P pager=off`.

## 11. Heredoc Pastes Getting Cut Off
- Several `cat > file << 'EOF' ... EOF` multi-line pastes were cut short mid-paste (e.g. terminal/clipboard limits), leaving the file incomplete or the terminal still waiting for the closing `EOF`.
- Fix: re-pasted the full block in one single paste rather than in pieces; verified file contents with `cat <file>` after every write before committing.

## 12. Accidental Credential Exposure in a Screenshot
- A screenshot shared for debugging included the `.env` file open in the editor, exposing source DB credentials in plain text.
- No source data was modified; this was a visibility issue, not a data integrity issue.
- Follow-up: flagged to the instructor as a heads-up in case the shared read-only class credential should be rotated.
