# SPDX-License-Identifier: AGPL-3.0-only
import asyncdispatch, strutils, json, os, times, algorithm
from json import JsonNode, parseJson, `$`
import jester

import router_utils
import ".."/[types]
import ../views/[general, archive]

export archive

const archiveDir = "./archived_tweets"
const archiveFile = archiveDir / "tweets.jsonl"

# إنشاء مجلد الأرشيف إذا لم يكن موجوداً
proc initArchive() =
  if not dirExists(archiveDir):
    createDir(archiveDir)

# حفظ تغريدة
proc saveTweet*(tweetId: string; tweetData: JsonNode): bool =
  initArchive()
  try:
    var f = open(archiveFile, fmAppend)
    defer: f.close()
    f.writeLine($tweetData)
    result = true
  except:
    result = false

# قراءة التغريدات المحفوظة
proc loadArchivedTweets*(limit: int = 100): seq[JsonNode] =
  initArchive()
  result = @[]
  if not fileExists(archiveFile):
    return
  
  try:
    var count = 0
    for line in archiveFile.lines:
      if count >= limit:
        break
      try:
        let tweet = parseJson(line)
        result.add(tweet)
        inc count
      except:
        continue
    # عكس الترتيب لعرض الأحدث أولاً
    reverse(result)
  except:
    discard

# معالجة حفظ التغريدة
proc processSaveTweet*(tweetId: string; tweetDataStr: string): bool =
  var tweetData: JsonNode
  try:
    if tweetDataStr.len > 0:
      tweetData = parseJson(tweetDataStr)
    else:
      tweetData = parseJson("{\"id\":\"" & tweetId & "\",\"saved_at\":\"" & $now() & "\"}")
    
    tweetData["id"] = %tweetId
    if "saved_at" notin tweetData:
      tweetData["saved_at"] = %($now())
    
    result = saveTweet(tweetId, tweetData)
  except:
    result = false

# حذف تغريدة من الأرشيف
proc deleteTweet*(tweetId: string): bool =
  initArchive()
  if not fileExists(archiveFile):
    return false
  
  try:
    var tempFile = archiveFile & ".tmp"
    var f = open(tempFile, fmWrite)
    defer: f.close()
    
    for line in archiveFile.lines:
      try:
        let tweet = parseJson(line)
        if tweet["id"].getStr() != tweetId:
          f.writeLine(line)
      except:
        continue
    
    moveFile(tempFile, archiveFile)
    result = true
  except:
    result = false

proc createArchiveRouter*(cfg: Config) =
  router archive:
    # عرض التغريدات المحفوظة (يجب أن يكون قبل routes المستخدمين)
    get "/archive/?":
      let prefs = cookiePrefs()
      let tweets = loadArchivedTweets(200)
      resp renderMain(renderArchive(tweets, prefs), request, cfg, prefs, "Archived Tweets")
    
    # تصدير الأرشيف (مؤقتاً معطل)
    # get "/archive/export":
    #   let tweets = loadArchivedTweets(10000)
    #   var jsonStr = "["
    #   for i, tweet in tweets:
    #     if i > 0:
    #       jsonStr &= ","
    #     jsonStr &= ($tweet)
    #   jsonStr &= "]"
    #   resp Http200, [("Content-Type", "application/json")], jsonStr
    
    # حفظ تغريدة
    post "/archive/save":
      let tweetId = @"tweet_id"
      let tweetDataStr = @"tweet_data"
      
      if processSaveTweet(tweetId, tweetDataStr):
        resp Http200, {"Content-Type": "application/json"}, "{\"status\":\"success\",\"message\":\"Tweet saved\"}"
      else:
        resp Http500, {"Content-Type": "application/json"}, "{\"status\":\"error\",\"message\":\"Failed to save tweet\"}"
    
    # حذف تغريدة
    post "/archive/delete":
      let tweetId = @"tweet_id"
      if deleteTweet(tweetId):
        resp Http200, [("Content-Type", "application/json")], "{\"status\":\"success\",\"message\":\"Tweet deleted\"}"
      else:
        resp Http500, [("Content-Type", "application/json")], "{\"status\":\"error\",\"message\":\"Failed to delete tweet\"}"

