install.packages("dplyr")
install.packages("rvest")
install.packages("lubridate")
library(dplyr)
library(rvest)
library(lubridate)
time<-now()
time<-gsub(" ","",time)
time<-gsub(":","",time)
time<-gsub("-","",time) 
time<-substr(time,1,10)
url <- read_html("https://weather.naver.com/")
time <- as.numeric(time)
all_weather<-NULL
all_time <- NULL
#_idHourly-2022060212 > i > span
for(i in 0:7){
  weather <-html_nodes(url,paste("#_idHourly-",time+i," > i > span",sep="")) %>%html_text
  if(length(weather)!=0){
     all_time<-c(all_time,time+i)
  }
  all_weather<-c(all_weather,weather)
}
df<- data.frame(pr=1:length(all_time),timed=all_time,weatherd=all_weather)
df
