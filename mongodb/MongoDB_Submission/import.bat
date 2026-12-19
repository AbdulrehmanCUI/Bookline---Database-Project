@echo off
REM Run this in a normal Command Prompt inside this folder (NOT inside mongosh)
mongoimport --db bookstore --collection books     --drop --file books.json     --jsonArray
mongoimport --db bookstore --collection customers --drop --file customers.json --jsonArray
mongoimport --db bookstore --collection orders    --drop --file orders.json    --jsonArray
mongoimport --db bookstore --collection authors   --drop --file authors.json   --jsonArray
pause
