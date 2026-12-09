# Review and limitations

## Review scope

- Technical consistency: reviewed the implementation narrative against the supplied runbooks, later operator-confirmed changes, and WLAN/NPS incident evidence. Historical planned configurations were not treated as deployed facts.
- Platform requirements and commands: checked Microsoft, UniFi, LTB and client-platform documentation listed in [references](../docs/references.md).
- Publication safety: constructed fictional lab inventory, paraphrased incident evidence, excluded raw production files, keys and certificates. Scanned the generated text for known project identifiers, production address patterns, MAC-like values, private key headers and digest-like strings. This is a targeted scan, not a full secret-scanner or employer approval.
- Local structural checks: verified relative Markdown targets, code-fence pairs and ZIP integrity; parsed both Compose example YAML files and linted the PHP example with PHP CLI.

## Not validated here

No Windows Server/AD CS/NPS lab, PowerShell runtime, Docker runtime or live network was available for end-to-end testing. The original nine scripts were subsequently read from the GitHub commit and passed the Windows PowerShell parser with zero syntax errors. This is static validation, not runtime verification. See the repository tests for repeatable static checks. Compose examples parse as YAML, but their environment substitution, image compatibility, mounted files, Apache/MongoDB configuration and security controls must be tested on a lab host. The UniFi fragment is an alternative documented container pattern, not an observed production configuration. The SSP fragment includes audit and rate-limit parameter names verified against upstream v1.8.2, but still requires image-specific HTTPS configuration and runtime security acceptance. Mermaid diagrams are logical source diagrams; GitHub rendering has not been verified.

This educational edition excludes production identifiers, raw operational evidence and private publication drafts. It does not assert organizational endorsement or production readiness. Cross-platform client tests, full departmental and roaming regression tests, recovery exercises and additional security segmentation enforcement are not claimed as completed. EAP-TLS is an adoption option only.

## Follow-up static review

Five static checks passed using direct PowerShell commands: script inventory, parser validation, ShouldProcess guards, LDAPS validation options, and RADIUS secret-handling patterns. A Pester test file is included; execution of that file was blocked by the reviewing workstation execution policy, which was left unchanged. This is not a successful Pester run or live deployment test. Run the tests on an authorized test host with Pester 3.4 and an approved script execution policy: `Invoke-Pester -Script ./tests/Portfolio.Tests.ps1`. This edition is prepared as a separate clean Git history, without importing earlier commits.
