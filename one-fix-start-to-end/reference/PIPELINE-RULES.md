# Run 5C pipeline rules (watcher: tools/run5c_pipeline.py, task Run5C-Pipeline, every 5 min)
1. Review on commit is live: a new lane tip gets "REVIEW NEEDED PIE-NNN sha" in status.txt and an inbox file to the Auditor and lead-eng. No RESULT line in 10 min gives "REVIEW STALE FAIL".
2. The Auditor writes a RESULT line to status.txt and "PASS <branch>" to review-queue.txt. A new tip needs a new review.
3. When every lane of a batch has PASS at its tip, the watcher writes "bN REVIEW ALL PASS" and "TRAIN DUE bN" and wakes the Auditor and lead-eng. Same if all lanes are committed and no train branch exists after 10 min.
4. Health FAIL: a ticket in_review 10 min with no review or train line, or a suite log idle 10 min with no result line. FAIL goes to health.txt and an Auditor inbox file.
5. Every line the watcher writes starts with the Pacific clock time. The watcher never runs Godot.
