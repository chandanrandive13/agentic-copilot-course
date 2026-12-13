## Copilot usage policy

Add this section to the end of `.github/copilot-instructions.md` (Lab 04, step 5).

- Copilot may be used to write, review and maintain test code, test data generators and test documentation in this repository.
- Copilot must not be given production data, credentials, customer data or anything listed in `.github/copilot-config.yml`.
- Code that Copilot or an agent generates is reviewed by a second person in a pull request before it is merged, exactly like hand-written code.
- Agents get the smallest tool list that does the job. Granting an agent edit, terminal or external-system tools is a reviewed change to its `.agent.md` file.
- Public-code matching is set to Blocked where the account allows it; where the organisation sets it, its policy applies.
- Owner of this policy: the test lead. Review it every quarter, and whenever an agent is given a new tool.
