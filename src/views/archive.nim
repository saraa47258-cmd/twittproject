# SPDX-License-Identifier: AGPL-3.0-only
import json
import karax/[karaxdsl, vdom]

import "../types"

proc renderSaveButton*(tweetId: string; isSaved: bool = false): VNode =
  let buttonClass = if isSaved: "save-btn saved" else: "save-btn"
  let buttonText = if isSaved: "✓ Saved" else: "Save Tweet"
  
  buildHtml(button(class=buttonClass, `data-tweet-id`=tweetId)):
    text buttonText

proc renderArchivedTweet*(tweetJson: JsonNode; prefs: Prefs): VNode =
  try:
    let tweetId = tweetJson["id"].getStr()
    let text = tweetJson{"text"}.getStr("")
    let username = tweetJson{"user", "username"}.getStr("")
    let fullname = tweetJson{"user", "fullname"}.getStr("")
    let savedAt = tweetJson{"saved_at"}.getStr("")
    
    buildHtml(tdiv(class="archived-tweet")):
      tdiv(class="archive-header"):
        tdiv(class="archive-user"):
          text fullname & " @" & username
        tdiv(class="archive-date"):
          text "Saved: " & savedAt
        button(class="delete-btn", `data-tweet-id`=tweetId):
          text "Delete"
      
      tdiv(class="archive-content"):
        verbatim text
      
      a(href="/" & username & "/status/" & tweetId, class="view-original"):
        text "View Original Tweet"
  except:
    buildHtml(tdiv):
      text "Error loading tweet"

proc renderArchive*(tweets: seq[JsonNode]; prefs: Prefs): VNode =
  buildHtml(tdiv(class="archive-container")):
    h1: text "Archived Tweets"
    
    tdiv(class="archive-stats"):
      text "Total: " & $tweets.len & " tweets"
    
    if tweets.len == 0:
      tdiv(class="archive-empty"):
        p: text "No archived tweets yet."
        p: text "Click 'Save Tweet' on any tweet to archive it."
    else:
      tdiv(class="archive-list"):
        for tweet in tweets:
          renderArchivedTweet(tweet, prefs)
      
      tdiv(class="archive-actions"):
        a(href="/archive/export", class="export-btn", download="tweets.json"):
          text "Export All (JSON)"

