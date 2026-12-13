# Lab 06 — reference solution

`vscode/mcp.json` goes to `.vscode/mcp.json` (the folder is called `vscode` here so VS Code does not load this copy).

## Expected tools after a window reload

| Server | Tools |
|---|---|
| `jira-mock` | `get_epic`, `get_acceptance_criteria`, `search_confluence` |
| `course-data` | `get_backlog`, `get_git_churn`, `list_test_files` |

## Expected result of the live call (step 5)

"Using the jira-mock tools, fetch epic CAC-101 and list its acceptance criteria verbatim" should show a call to `get_epic` and/or `get_acceptance_criteria`, and return epic **CAC-101 "Task attachments"** (status In Progress) with these six criteria, word for word:

1. A user can attach up to 5 files to a task; the 6th attempt is rejected with an inline message.
2. Allowed types are png, jpg, pdf and txt; any other extension is rejected with an inline message naming the allowed types.
3. Each file may be at most 5 MB; oversized files are rejected before upload starts.
4. uploads should be fast
5. An attachment can be removed from the task before saving, and the removal is reflected in the attachment counter.
6. the UI should feel intuitive

Numbers 4 and 6 are the two deliberately vague criteria that Lab 07 must flag. If the reply paraphrases the criteria instead of quoting them, or lists anything that is not above, the model answered from memory instead of calling the tool: look for the tool call in the chat panel.
