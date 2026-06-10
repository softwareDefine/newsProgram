#초기 설정
install.packages('rvest')
install.packages('RMySQL')
install.packages('dplyr')
install.packages('devtools')
install.packages('lubridate')
devtools::install_github("ropensci/googleLanguageR")
library(lubridate)
library(devtools)
library(googleLanguageR)
library(rvest)
library(RMySQL)
library(dplyr)
GL_AUTH="C:/Users/82104/Desktop/R program/my-project-01-346112-6b3069aaccc3.json"
gl_auth("C:/Users/82104/Desktop/R program/my-project-01-346112-6b3069aaccc3.json")
#db 연결부분
con <- dbConnect(MySQL(),user="root",password="1234",hostname="127.0.0.1",dbname="news",client.flag=CLIENT_MULTI_RESULTS)
dbSendQuery(con, 'set character set "utf8mb4"')
del<-dbGetQuery(con,"select count(*) from `ytn`;")
del
#뉴스 부분
dele<-del[1][[1]]
for(x in dele:1){
  dbSendQuery(con,paste("DELETE from `ytn` Where pr=",x,sep=""))
}
date <- paste(substr(Sys.Date(),1,4),substr(Sys.Date(),6,7),substr(Sys.Date(),9,10),sep="")
atext<- NULL
ahref<- NULL
for(i in 1:3){
   news <- read_html(paste("https://news.naver.com/main/list.naver?mode=LPOD&mid=sec&oid=052&listType=title&date=",date,"&page=",i,sep=""))
  text <- html_nodes(news,'.type02 li') %>% html_nodes(,'a') %>% html_text()
  text<-gsub('\"',"",text)
  text<-gsub('\'',"",text)
  text
  href <-html_nodes(news,'.type02 li') %>% html_nodes(,'a') %>% html_attrs()
  atext<-c(atext,text)
  ahref<-c(ahref,href)
}
ahref
head(ahref)
tail(atext)
ahref<-gsub("https://n.news.naver.com/mnews/article/052/","",ahref)
ahref <- substr(ahref,10,40)
ahref <- gsub("\"","",ahref)
ahref
#링크 앞부분 (공통부분)
datahead <- "https://n.news.naver.com/mnews/article/052/"
#영어 번역 중
#150행이 정상
df<-data.frame(pr=1:length(ahref),title=gl_translate(atext,target="en")$translatedText,link=ahref)
View(df)
#데이타 프레임을 SQL에 넣을 것이다.
dbSendQuery(con,"use `news`")
#없는거 확인
dbGetQuery(con,"select *  from `ytn`")
#dbSendQuery(con,paste("INSERT INTO `ytn` VALUES","(3,Trial ofUkrai nian pri son ersofw arwho surrend eredatM ariupolWorkswillbeheldsoon','sdfsdfsdfsf')"))
for(i in 1:length(ahref)){
  a<-df[["pr"]][i]
  b<-as.character(substr(df[["title"]][i],1,255))
  c<-substr(df[["link"]][i],1,10)
  dbSendQuery(con,paste("INSERT INTO `ytn` VALUES",paste('(',a,',',as.character('"'),b,as.character('"'),',',c,')',sep="")))
}
#dbSendQuery(con,paste("INSERT INTO `ytn` VALUES",paste('(',df[["pr"]][1],',',gsub(" ","",as.character(substr(df[["title"]][1],1,255))),',',substr(df[["link"]][1],1,10),')',sep="")))
setwd("C:/Users/82104/Desktop/R program")
write.csv(df,"뉴스 추출3.csv")
#날씨 스크래핑 부분
all_weather<-NULL
all_time <- NULL
time<-now()
for(i in 1:24){
  t<-time+3600*i
  t<-gsub(" ","",t)
  t<-gsub(":","",t)
  t<-gsub("-","",t) 
  t<-substr(t,1,10)
  all_time<-c(all_time,t)
}
all_time
url <- read_html("https://weather.naver.com/")
#_idHourly-2022060212 > i > span
for(i in 1:24){ 
  weather <-html_nodes(url,paste("#_idHourly-",all_time[[i]]," > i > span",sep="")) %>%html_text
  all_weather<-c(all_weather,weather)
}
all_weather
all_time
weatherdf<- data.frame(pr=1:length(all_time),time=all_time,weather=gl_translate(all_weather,target="en")$translatedText)
View(weatherdf)
for(x in nrow(weatherdf):1){
  dbSendQuery(con,paste("DELETE from `weather` Where pr=",x,sep=""))
}
for(x in 1:nrow(weatherdf)){
  a1<-weatherdf[["pr"]][x]
  b1<-weatherdf[["time"]][x]
  c1<-weatherdf[["weather"]][x]
  dbSendQuery(con,paste("INSERT INTO `weather` VALUES",paste('(',a1,',',b1,',',as.character('"'),gl_translate(c1,target="en")$translatedText,as.character('"'),')',sep="")))
}
#자 이제 SQL로 가봅시다!
#dbWriteTable(con, "weather", weatherdf, row.names = FALSE, append=TRUE)
#증권 부분
'후에 추가 예정'