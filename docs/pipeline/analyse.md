# analyse

```
{
  "key": "CAC-101",
  "summary": "Task attachments",
  "description": "Users can attach files to a task (create and edit flows). Attachments are listed on the task card, can be removed before saving, and are scanned before storage. Max 5 attachments per task.",
  "status": "In Progress"
}

AC-1: A user can attach up to 5 files to a task; the 6th attempt is rejected with an inline message.
AC-2: Allowed types are png, jpg, pdf and txt; any other extension is rejected with an inline message naming the allowed types.
AC-3: Each file may be at most 5 MB; oversized files are rejected before upload starts.
AC-4: uploads should be fast
AC-5: An attachment can be removed from the task before saving, and the removal is reflected in the attachment counter.
AC-6: the UI should feel intuitive
```
