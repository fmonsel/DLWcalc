#--------------------------------------------------------------------#
#### *** Session info  ####
#--------------------------------------------------------------------#

#R version 4.3.2 (2023-10-31 ucrt)
#Platform: x86_64-w64-mingw32/x64 (64-bit)
#Running under: Windows 10 x64 (build 19045)
#Author: mof

#--------------------------------------------------------------------#
#### *** Clean the workspace  ####
#--------------------------------------------------------------------#

rm(list=ls()) # run when starting a new session of calculations

#--------------------------------------------------------------------#
#### *** Open necessary packages  ####
#--------------------------------------------------------------------#
#install.packages("openxlsx")
#install.packages("tidyverse")
#install.packages("ggplot2")
#install.packages("plyr")
#install.packages("data.table")
#install.packages("ggpmisc")

library(openxlsx)
library(tidyverse)
library(ggplot2)
library(plyr)
library(data.table)
library(ggpmisc)

#--------------------------------------------------------------------#
#### *** Opening and selecting data  ####
#--------------------------------------------------------------------#


# ** INPUT STRUCTURE: data <- as.data.frame(read.xlsx("PATH FOR THE EXCEL FILE CONTAINING THE DATA.xlsx", sheet = "NAME OF THE SPECIFIC EXCEL SHEET WHICH CONTAINS THE INPUT DATA", 1,  rowNames = TRUE)) 
data <- as.data.frame(read.xlsx("input_data.xlsx", sheet = "depleted_3points", 1,  rowNames = TRUE)) 

#

data <- data[,-1] 

#--------------------------------------------------------------------#
#### *** Attributing variables  ####
#--------------------------------------------------------------------#

BM <- data[1,]
Mix <- data[2,]
CL <- data[3,]
RQ <- data[4,]
A <-  data[5,]
a <- data[6,]
dose_2H <- data[7,]
dose_18O <- data[8,]
dose_17O <- data[8,]#
W <- data[9,]
delta2H_water <- data[10,]#
dose_enrichment_2H <- round(data[11,],2)
enrichment_2H_in_18O <- round(data[12,],2)
delta18O_water <- data[13,]#
dose_enrichment_18O <- round(data[14,],2)
enrichment_18O_in_2H <- round(data[15,],2)
delta17O_water <- data[14,]#
dose_enrichment_17O <- data[17,]#
enrichment_17O_in_2H <- round(data[18,],2)#
delta2H <- data[19:29,]
delta18O <- data[30:40,]
delta17O <- data[41:51,]#

#--------------------------------------------------------------------#
#### *** Extracting accurate time points  ####
#--------------------------------------------------------------------#

dates <- data[52:62,]
times <- data[63:73,]

dates. <- dates %>%
  dplyr::mutate(across(everything(), ~ as.Date(.x, format="%Y-%m-%d"))) 
times. <- times %>%
  dplyr::mutate(across(everything(), ~ as.times(.x))) 

timestamps <- data.frame(Map(paste, setNames(dates., names(dates.)), times., 
                             MoreArgs = list(sep = " "))) 

time_postdose <- timestamps[2:nrow(timestamps),] 
time0 <- timestamps[1,]
time0 <- as.data.frame(time0[rep(seq_len(nrow(time0)), each = (nrow(timestamps)-1)), ]) 

times0. <- time0 %>%
  dplyr::mutate(across(everything(), ~ as.POSIXct(.x, format= "%Y-%m-%d %H:%M:%OS"))) 
time_postdose. <- time_postdose %>%
  dplyr::mutate(across(everything(), ~ as.POSIXct(.x, format= "%Y-%m-%d %H:%M:%OS"))) 

time_diff <- as.data.frame(time_postdose. - times0.) 

time_diff_num <- time_diff %>%
  dplyr::mutate(across(everything(), ~ as.numeric(.x))) 

Timepoint <- time_diff_num/24 

#--------------------------------------------------------------------#
#### *** Calculate effective enrichments  ####
#--------------------------------------------------------------------#

effective_enrichment_2H <- ((dose_2H * dose_enrichment_2H) + (dose_18O * enrichment_2H_in_18O)) / (dose_2H + dose_18O)
effective_enrichment_17O <- ((dose_18O * dose_enrichment_17O) + (dose_2H * enrichment_17O_in_2H)) / (dose_2H + dose_18O)

#--------------------------------------------------------------------#
#### *** Transforming to ppm  ####
#--------------------------------------------------------------------#

# According to IAEA in examples' session:

#ppm2H_water <- (1000000/(1+(1/(((delta2H_water/1000)+1)*0.00015576))))
#ppm2H_diluted_dose <- (1000000/(1+(1/(((delta2H_diluted_dose/1000)+1)*0.00015576))))
#ppm18O_water <- (1000000/(1+(1/(((delta18O_water/1000)+1)*0.0020052))))
#ppm18O_diluted_dose <- (1000000/(1+(1/(((delta18O_diluted_dose/1000)+1)*0.0020052))))
#ppm2H <-(1000000/(1+(1/(((delta2H/1000)+1)*0.00015576))))
#ppm18O <- (1000000/(1+(1/(((delta18O/1000)+1)*0.0020052))))

# As described in other sources :

#ppm2H_water <- (1000000/((1/(((delta2H_water/1000)+1)*0.00015576))))
#ppm2H_diluted_dose <- (1000000/((1/(((delta2H_diluted_dose/1000)+1)*0.00015576))))
#ppm18O_water <- (1000000/((1/(((delta18O_water/1000)+1)*0.0020052))))
#ppm18O_diluted_dose <- (1000000/((1/(((delta18O_diluted_dose/1000)+1)*0.0020052))))
#ppm2H <-(1000000/((1/(((delta2H/1000)+1)*0.00015576))))
#ppm18O <- (1000000/((1/(((delta18O/1000)+1)*0.0020052))))

# the same as in:

VSMOW_2H <- 155.76  # Natural abundance of 2H in ppm
VSMOW_18O <- 2005.2 # Natural abundance of 2H in ppm
VSMOW_17O <- 379.9 # Natural abundance of 17O in ppm #


ppm_dose_enrichment_2H <- VSMOW_2H * (1 + dose_enrichment_2H / 1000)
ppm_dose_enrichment_18O <- VSMOW_18O * (1 + dose_enrichment_18O / 1000)
ppm_dose_enrichment_17O <- VSMOW_17O * (1 + dose_enrichment_17O / 1000)

ppm_enrichment_2H_in_18O <- VSMOW_2H * (1 + enrichment_2H_in_18O / 1000)
ppm_enrichment_17O_in_2H  <- VSMOW_17O * (1 + enrichment_17O_in_2H  / 1000)

ppm_effective_enrichment_2H <- VSMOW_2H * (1 + effective_enrichment_2H / 1000)
ppm_effective_enrichment_17O <- VSMOW_17O * (1 + effective_enrichment_17O / 1000)

ppm2H_water <- VSMOW_2H * (1 + delta2H_water / 1000) 
ppm18O_water <- VSMOW_18O * (1 + delta18O_water / 1000)
ppm17O_water <- VSMOW_17O * (1 + delta17O_water / 1000)

ppm2H <- VSMOW_2H * (1 + delta2H / 1000)
ppm18O <- VSMOW_18O * (1 + delta18O / 1000)
ppm17O <- VSMOW_17O * (1 + delta17O / 1000)

#--------------------------------------------------------------------#
#### *** Calculating deviations  ####
#--------------------------------------------------------------------#

delta2H_DD <- ppm_dose_enrichment_2H - ppm2H_water # normal
delta17O_DD <- ppm17O_water-ppm_dose_enrichment_17O  # 🚩 altered here!######

ppm2H_baseline <- ppm2H[1,]
ppm2H_postdose <- ppm2H[2:11,]

ppm18O_baseline <- ppm18O[1,]
ppm18O_postdose <- ppm18O[2:11,]

ppm17O_baseline <- ppm17O[1,]
ppm17O_postdose <- ppm17O[2:11,]

rep_ppm2H_baseline <- ppm2H_baseline[rep(row.names(ppm2H_baseline), times = 10), ]
delta2H_BW <- ppm2H_postdose-rep_ppm2H_baseline
ln_delta2H_BW <- log(delta2H_BW)

rep_ppm18O_baseline <- ppm18O_baseline[rep(row.names(ppm18O_baseline), times = 10), ]
#delta18O_BW <- ppm18O_postdose-rep_ppm18O_baseline
delta18O_BW <- -(ppm18O_postdose-rep_ppm18O_baseline) # 🚩altered here!######
#rownames(delta18O_BW) <- rownames(ppm18O_postdose) # 
ln_delta18O_BW <- log(delta18O_BW) # 🚩 altered here!######

rep_ppm17O_baseline <- ppm17O_baseline[rep(row.names(ppm17O_baseline), times = 10), ]
#delta18O_BW <- ppm18O_postdose-rep_ppm18O_baseline
delta17O_BW <- -(ppm17O_postdose-rep_ppm17O_baseline) # 🚩altered here!######
#rownames(delta18O_BW) <- rownames(ppm18O_postdose) # 
ln_delta17O_BW <- log(delta17O_BW) # 🚩 altered here!######


#--------------------------------------------------------------------#
#### *** Performing linear regression and extracting info ####
#--------------------------------------------------------------------#

n <- ncol(delta2H) # number of participants in the dataset
#lm_2H <- lapply(1:n, function(x) lm(ln_delta2H_BW[,x] ~ Timepoint))
lm_2H <- lapply(1:n, function(x) lm(ln_delta2H_BW[,x] ~ Timepoint[,x]))
lm_2H_coef <- sapply(lm_2H, coef)
#lm_18O <- lapply(1:n, function(x) lm(ln_delta18O_BW[,x] ~ Timepoint))
lm_18O <- lapply(1:n, function(x) lm(ln_delta18O_BW[,x] ~ Timepoint[,x]))
lm_18O_coef <- sapply(lm_18O, coef)
lm_17O <- lapply(1:n, function(x) lm(ln_delta17O_BW[,x] ~ Timepoint[,x]))
lm_17O_coef <- sapply(lm_17O, coef)


names(lm_2H) <- names(ln_delta2H_BW)
names(lm_18O) <- names(ln_delta18O_BW)
names(lm_17O) <- names(ln_delta17O_BW)


summ_lm_2H <- ldply(lm_2H, function(x) {r.sq <- summary(x)$r.squared
              intercept <- summary(x)$coefficients[1]
              slope <- summary(x)$coefficients[2]
              data.frame(r.sq, intercept, slope)})
rownames(summ_lm_2H) <- colnames(delta2H) 
summ_lm_2H 

summ_lm_18O <- ldply(lm_18O, function(x) {r.sq <- summary(x)$r.squared
              intercept <- summary(x)$coefficients[1]
              slope <- summary(x)$coefficients[2]
              data.frame(r.sq, intercept, slope)})
rownames(summ_lm_18O) <- colnames(delta18O) 
summ_lm_18O

summ_lm_17O <- ldply(lm_17O, function(x) {r.sq <- summary(x)$r.squared
intercept <- summary(x)$coefficients[1]
slope <- summary(x)$coefficients[2]
data.frame(r.sq, intercept, slope)})
rownames(summ_lm_17O) <- colnames(delta17O) 
summ_lm_17O

#--------------------------------------------------------------------#
#### *** Calculations of TBW, rCO2 and TEE  ####
#--------------------------------------------------------------------#

kd <- summ_lm_2H$slope
ko <- summ_lm_17O$slope 
ko/kd

# Isotope dilution space - Using the intercept method -------

intercept_2H<-exp(summ_lm_2H$intercept)
intercept_18O<-exp(summ_lm_18O$intercept)
intercept_17O<-exp(summ_lm_17O$intercept)
enrichment.at.t0_2H <- ppm2H_baseline+intercept_2H
enrichment.at.t0_18O <- ppm18O_baseline-intercept_18O
enrichment.at.t0_17O <- ppm17O_baseline-intercept_17O


Nd.inter = (dose_2H+dose_17O) * (enrichment.at.t0_2H - ppm_effective_enrichment_2H)/(ppm2H_baseline - enrichment.at.t0_2H) 
Nd = Nd.inter/1000 # in kg
Nd

No.inter = (dose_17O+dose_2H) * ((enrichment.at.t0_17O - ppm_effective_enrichment_17O)/(ppm17O_baseline - enrichment.at.t0_17O)) 
No = No.inter/1000 # in kg
No
Nd/No


TBWd_kg <- Nd/1.041
TBWo_kg <- No/1.007
TBW.avg_kg <- (TBWd_kg+TBWo_kg)/2
TBW.avg_mol <- TBW.avg_kg * 1000/18.0153

rCO2_mol.d1 <- 0.455*TBW.avg_mol*((1.007*-ko)-(1.041*-kd))
rCO2_L.d1 <- rCO2_mol.d1*22.414
rCO2_L.d1

TEE_kcal.d1 <- rCO2_L.d1*(1.10+(3.90/RQ))
TEE_kcal.d1
TEE_kJ.d1 <- TEE_kcal.d1*4.184
TEE_MJ.d1 <- TEE_kJ.d1/1000


# According to Speakman et al (2021) equations, using the intercept method ----

TBW.avg_kg.2021 <- ((No/1.007)+(Nd/1.043))/2
TBW.avg_mol.2021 <- TBW.avg_kg.2021*1000/18.0153

rCO2_L.d1.2021 <- (TBW.avg_mol.2021*((0.45859*-ko)-(0.47498*-kd)))*22.26

TEE_MJ.d1.2021 <- rCO2_L.d1.2021*(1.106+(3.94/RQ))*(4.184/1000)


# Other parameters, based on the intercept method output ----

FFM_kg <- TBW.avg_kg/0.732
FFM_kg.2021 <- TBW.avg_kg.2021/0.732
Fat_kg <- BM-FFM_kg
Fat_kg.2021 <- BM-FFM_kg.2021
Body.fat_perc <- Fat_kg/BM*100
Body.fat_perc.2021 <- Fat_kg.2021/BM*100


#Isotope dilution space - Using the plateau method ----

#can be adjusted according to the samples that should be used (ideally, from a same day)
# average plateau enrichment or the 1st time point after the dose (day 0, 3h) to the 3rd time point after the dose (day 0, 7h), i.e: T02, T03 and T04
# here we used 5h and 7h, to assure that equilibration was reached

delta_2H.BW.avg.2.3 <- colMeans(rbind.data.frame(delta2H_BW["delta2H_T03",], delta2H_BW["delta2H_T04",]), na.rm = TRUE) 
delta_17O.BW.avg.2.3  <- colMeans(rbind.data.frame(delta17O_BW["delta17O_T03",], delta17O_BW["delta17O_T04",]), na.rm = TRUE) 
ppm2H_postdose.avg.2.3 <- colMeans(rbind.data.frame(ppm2H_postdose["delta2H_T03",], ppm2H_postdose["delta2H_T04",]), na.rm = TRUE) 
ppm17O_postdose.avg.2.3 <- colMeans(rbind.data.frame(ppm17O_postdose["delta17O_T03",], ppm17O_postdose["delta17O_T04",]), na.rm = TRUE) 

#Nd.plat <- ((W*A/a))*((delta2H_DD/delta_2H.BW.avg.1.2.3)/1000)-(2*CL)
#No.plat <- ((W*A/a))*((delta18O_DD/delta_18O.BW.avg.1.2.3)/1000)-(2*CL)


Nd.plat= (dose_2H+dose_17O)*(ppm_effective_enrichment_2H -ppm2H_postdose.avg.2.3) /(delta_2H.BW.avg.2.3)
Nd.plat=Nd.plat/1000
Nd.plat
No.plat= (dose_17O+dose_2H)*(-ppm_effective_enrichment_17O +ppm17O_postdose.avg.2.3) /(delta_17O.BW.avg.2.3)
No.plat=No.plat/1000
Nd.plat/No.plat


TBWd_kg.plat <- Nd.plat/1.041
TBWo_kg.plat <- No.plat/1.007
TBWd_kg.plat

TBW.avg_kg.plat <- (TBWd_kg.plat+TBWo_kg.plat)/2
TBW.avg_mol.plat <- TBW.avg_kg.plat * 1000/18.0153


rCO2_mol.d1.plat <- 0.455*TBW.avg_mol.plat*((1.007*-ko)-(1.041*-kd))
rCO2_L.d1.plat <- rCO2_mol.d1.plat*22.414

(1.007*-ko)
(1.041*-kd)

TEE_kcal.d1.plat <- rCO2_L.d1.plat*(1.10+(3.90/RQ))

TEE_kJ.d1.plat <- TEE_kcal.d1.plat*4.184
TEE_MJ.d1.plat <- TEE_kJ.d1.plat/1000

TEE_kcal.d1.plat

# According to Speakman et al (2021) equations, using the intercept method ----

TBW.avg_kg.2021.plat <- ((No.plat/1.007)+(Nd.plat/1.043))/2
TBW.avg_mol.2021.plat <- TBW.avg_kg.2021.plat*1000/18.0153

rCO2_L.d1.2021.plat <- (TBW.avg_mol.2021.plat*((0.45859*-ko)-(0.47498*-kd)))*22.26

TEE_MJ.d1.2021.plat <- rCO2_L.d1.2021.plat*(1.106+(3.94/RQ))*(4.184/1000)

# Other parameters, based on the plateau method output ----

FFM_kg.plat <- TBW.avg_kg.plat/0.732
FFM_kg.2021.plat <- TBW.avg_kg.2021.plat/0.732
Fat_kg.plat <- BM-FFM_kg.plat
Fat_kg.2021.plat <- BM-FFM_kg.2021.plat
Body.fat_perc.plat <- Fat_kg.plat/BM*100
Body.fat_perc.2021.plat <- Fat_kg.2021.plat/BM*100


# Preparing the main output as a dataframe ----

DLW_results <- rbind.data.frame("TBWd (kg)" = TBWd_kg,
                                "TBWo (kg)" = TBWo_kg,
                                "TBW avg (kg)" = TBW.avg_kg,
                                "TBW avg (mol)" =  TBW.avg_mol,
                                "rCO2 (mol/d)" = rCO2_mol.d1,
                                "rCO2 (L/d)" = rCO2_L.d1,
                                "TEE (kcal/d)" = TEE_kcal.d1,
                                "TEE (MJ/d)" = TEE_MJ.d1,
                                "TBW avg (kg) [Speakman 2021]" = TBW.avg_kg.2021,
                                "TBW avg (mol) [Speakman 2021]" = TBW.avg_mol.2021,
                                "rCO2 (L/d) [Speakman 2021]" = rCO2_L.d1.2021,
                                "TEE (MJ/d) [Speakman 2021]"= TEE_MJ.d1.2021,
                                "TEE (kcal/d) [Speakman 2021]"= TEE_MJ.d1.2021*239,
                                "TBW avg (kg) [Plateau method]" = TBW.avg_kg.plat, 
                                "TBW avg (mol) [Plateau method]" = TBW.avg_mol.plat,
                                "rCO2 (L/d) [Plateau method]" = rCO2_L.d1.plat,
                                "TEE (MJ/d) [Plateau method]"= TEE_MJ.d1.plat,
                                "TEE (kcal/d) [Plateau method]"= TEE_MJ.d1.plat*239,
                                "TBW avg (kg) [Speakman 2021, Plateau method]" = TBW.avg_kg.2021.plat, 
                                "TBW avg (mol) [Speakman 2021, Plateau method]" = TBW.avg_mol.2021.plat,
                                "rCO2 (L/d) [Speakman 2021, Plateau method]" = rCO2_L.d1.2021.plat,
                                "TEE (MJ/d) [Speakman 2021, Plateau method]"= TEE_MJ.d1.2021.plat,
                                "TEE (kcal/d) [Speakman 2021, Plateau method]"= TEE_MJ.d1.2021.plat*239,
                                "FFM (kg)" = FFM_kg,
                                "FFM (kg) [Speakman 2021]" = FFM_kg.2021,
                                "Fat (kg)" = Fat_kg,
                                "Fat (kg) [Speakman 2021]" = Fat_kg.2021,
                                "Body fat (%)" = Body.fat_perc,
                                "Body fat (%) [Speakman 2021]" = Body.fat_perc.2021,
                                "FFM (kg) [Plateau method]" = FFM_kg.plat,
                                "FFM (kg) [Speakman 2021, Plateau method]" = FFM_kg.2021.plat,
                                "Fat (kg) [Plateau method]" = Fat_kg.plat,
                                "Fat (kg) [Speakman 2021, Plateau method]" = Fat_kg.2021.plat,
                                "Body fat (%) [Plateau method]"= Body.fat_perc.plat,
                                "Body fat (%) [Speakman 2021, Plateau method]"= Body.fat_perc.2021.plat
                                ) 

DLW_results # can be exported to Excel later


#--------------------------------------------------------------------#
#### *** Quality control check  ####
#--------------------------------------------------------------------#

# R^2 must be >0.99

R.sq_check <- ifelse(summ_lm_2H$r.sq>0.99 & summ_lm_17O$r.sq>0.99, "Passed", "Failed")

R.sq_check
# Nd/No must be between 1.000 and 1.070, ideally 1.041
ratio_Nd.No <- Nd/No 
ratio_Nd.No_check <- ifelse(ratio_Nd.No>1.000 & ratio_Nd.No<1.070, "Passed", "Failed")

ratio_Nd.No.plat <- Nd.plat/No.plat 
ratio_Nd.No.plat_check <- ifelse(ratio_Nd.No.plat>1.000 & ratio_Nd.No.plat <1.070, "Passed", "Failed")

# ko/kd  should lie between 1.1 and 1.7
ratio_ko.kd <- ko/kd 
ratio_ko.kd_check <- ifelse(ratio_ko.kd>1.1 & ratio_ko.kd<1.7, "Passed", "Failed")


# 17-O enrichment in the last day should be >16 ppm # 🚩altered here! #####

last.valid.timepoint <- function(x)   tail(x[!is.na(x)], 1) # function to pull the measurements at the last valid time points

ppm17O.lastday  <- sapply(ppm17O_postdose, last.valid.timepoint) 
#ppm.xs18O.lastday <- ppm18O.lastday-ppm18O_baseline 
ppm.xs17O.lastday <- ppm17O_baseline-ppm17O.lastday
ppm.xs17O.lastday.variation <- (ppm.xs17O.lastday/ppm17O_baseline)*100
ppm.xs17O.lastday_check <- ifelse(ppm.xs17O.lastday>16, "Passed", "Failed")

 
# 2-H enrichment in the last day should be >20 ppm

ppm2H.lastday  <- sapply(ppm2H_postdose, last.valid.timepoint) #
ppm.xs2H.lastday <-ppm2H.lastday-ppm2H_baseline
ppm.xs2H.lastday_check <- ifelse(ppm.xs2H.lastday>20, "Passed", "Failed")


# Post-dose sample measurements from the same day cannot vary more than 4%

sd.2H_intraday <- apply(X=ppm2H_postdose[1:3,], MARGIN=2, FUN=sd, na.rm=TRUE)
sd.17O_intraday <- apply(X=ppm17O_postdose[1:3,], MARGIN=2, FUN=sd, na.rm=TRUE)
mean.2H_intraday <- apply(X=ppm2H_postdose[1:3,], MARGIN=2, FUN=mean, na.rm=TRUE)
mean.17O_intraday <- apply(X=ppm17O_postdose[1:3,], MARGIN=2, FUN=mean, na.rm=TRUE)

CV.2H_intraday <- (sd.2H_intraday/mean.2H_intraday)*100
CV.17O_intraday <- (sd.17O_intraday/mean.17O_intraday)*100

CV.2H_intraday_check <- ifelse(CV.2H_intraday<4, "Passed", "Failed")
CV.17O_intraday_check <- ifelse(CV.17O_intraday<4, "Passed", "Failed")

DLW_QC_results <- rbind.data.frame("R^2 2-H"=summ_lm_2H$r.sq,
                           "R^2 17-0"=summ_lm_17O$r.sq,
                           "Nd/No"= ratio_Nd.No,
                           "Nd/No [Plateau method]" = ratio_Nd.No.plat,
                           "xs2-H last day (ppm)" = ppm.xs2H.lastday,
                           "xs17-O last day (ppm)" = ppm.xs17O.lastday,
                           "2-H intraday variation (%)" = CV.2H_intraday,
                           "17-O intraday variation (%)" = CV.17O_intraday)

DLW_QC_flags <- rbind.data.frame("R^2 check"=R.sq_check,
                           "Nd/No check"= ratio_Nd.No_check,
                           "Nd/No [Plateau method] check" = ratio_Nd.No.plat_check, 
                           "ko/kd" = ratio_ko.kd_check,
                           "ko/kd check" = ratio_ko.kd_check,
                           "xs2-H last day check" = ppm.xs2H.lastday_check,
                           "xs17-O last day check" = ppm.xs17O.lastday_check,
                           "2-H intraday check" = CV.2H_intraday_check,
                           "17-O intraday check" = CV.17O_intraday_check) 

DLW_QC_results # can be exported to Excel later
DLW_QC_flags # can be exported to Excel later

#--------------------------------------------------------------------#
#### *** To export DLW results + QCs to Excel file  ####
#--------------------------------------------------------------------#

DLW_results <- as.data.table(DLW_results, keep.rownames = TRUE) # results of main calculations
DLW_QC_results <- as.data.table(DLW_QC_results, keep.rownames = TRUE) # results for QC parameters
DLW_QC_flags <- as.data.table(DLW_QC_flags, keep.rownames = TRUE) # flags obtained for QC parametes

list <- list("DLW results_depleted" = DLW_results,
             "DLW quality check parameters" = DLW_QC_results,
             "DLW quality check flags" = DLW_QC_flags)

# Activate the line "write.xlsx(...)" to export as an Excel file (remove the `#`)
# Edit the file names as desired, STRUCTURE: write.xlsx(list, "MY FILE NAME_v0.xlsx") 
# WARNING: files saved with the same name in the same file path will be overwritten!

write.xlsx(list,
           "DLW results_depleted_adjTP_17O_3points.xlsx") # 🚩change file name! #####


#--------------------------------------------------------------------#
#### *** Linear regression plots  ####
#--------------------------------------------------------------------#

# Preparing input data

Time_mark <- c(rep(rownames(Timepoint), times=ncol(Timepoint)))


Timepoint_long <- pivot_longer(as.data.frame(Timepoint), cols = everything(),
                               names_to =  "Sample", values_to = "Time") 

ln_delta2H_long <- pivot_longer(as.data.frame(ln_delta2H_BW), cols = everything(),
                                names_to =  "Sample", values_to = "Enrichment") %>%
  mutate(Isotope = "2-H")

ln_delta17O_long <- pivot_longer(as.data.frame(ln_delta17O_BW), cols = everything(),
                                 names_to = "Sample", values_to = "Enrichment") %>%
  mutate(Isotope = "17-O")

ln_delta2H_long <- ln_delta2H_long%>%arrange(Sample)
ln_delta2H_long. <- data.frame("Time_mark"=Time_mark, ln_delta2H_long)

ln_delta17O_long <- ln_delta17O_long%>%arrange(Sample)
ln_delta17O_long. <- data.frame("Time_mark"=Time_mark, ln_delta17O_long)


Timepoint_long <- Timepoint_long%>%arrange(Sample)
Timepoint_long. <- data.frame("Time_mark"=Time_mark, Timepoint_long)


df_y_long <- bind_rows(ln_delta2H_long., ln_delta17O_long.)


merged_data. <- merge(df_y_long, Timepoint_long., by=c("Sample", "Time_mark"))


# Generate plots for each sample

plot_list <- list()
samples <- unique(merged_data.$Sample)

for (sample in samples) {
  sample_data <- merged_data. %>% filter(Sample == sample)
  
  # Debug: Check the sample data
  print(sample_data)
  
  p <- ggplot(data = sample_data, aes(x = Time, y = Enrichment, color = Isotope, shape = Isotope)) +
    geom_point(shape=21, size = 2, colour = "black", fill = "white", stroke = 0.5) +
    scale_color_manual(values = c("darkorange3", "steelblue")) +
    theme_bw(base_size = 12) +
    theme(axis.line = element_line(color = 'black'),
          plot.background = element_blank(),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_blank()) +
    ylab("Ln (ppm excess)") + 
    xlab("Time (days)") +
    geom_smooth(method = "lm", se = FALSE, fullrange = TRUE, aes(color = Isotope)) +
    stat_poly_line(size=0.5, alpha=0.3) +
    stat_poly_eq(use_label(c("eq", "R2")), na.rm=TRUE, label.x="right", label.y = "top",
                 rr.digits=3, coef.digits = 3, size=4.1, vstep=0.08) +
    ggtitle(paste0("Plot for ", sample))
  
  print(p)
  plot_list[[sample]] <- p
}

# Exporting plots

setwd("out_dir") # path where we want the plots to be saved, change accordingly
# WARNING: Be aware that plots with the same name and in the same folder will be overwritten!! If this is not desired, please change the term "_v0" in the next lines to a variation, such as "_v1" 

for (sample in samples) {
  file_name <- paste0("Plot_", sample,
                      "_depleted_adjTP_17O_3points", # 🚩change file name! #####
                      ".png",  sep="")
  png(file_name, res = 300, width = 1500, height = 1000)
  print(plot_list[[sample]])
  dev.off()
}



#--------------------------------------------------------------------#
#### *** Residual plots  ####
#--------------------------------------------------------------------#

# Preparing input data

intercepts.2H <-as.data.frame(t(replicate(10, summ_lm_2H$intercept)))
intercepts.17O <-as.data.frame(t(replicate(10, summ_lm_17O$intercept)))

slopes.2H <-as.data.frame(t(replicate(10, summ_lm_2H$slope)))
slopes.17O <-as.data.frame(t(replicate(10, summ_lm_17O$slope)))

residuals.2H <- ln_delta2H_BW-((Timepoint*slopes.2H)+intercepts.2H)
residuals.17O <- ln_delta17O_BW-((Timepoint*slopes.17O)+intercepts.17O)


Time_mark <- c(rep(rownames(Timepoint), times=ncol(Timepoint)))


Timepoint_long <- pivot_longer(as.data.frame(Timepoint), cols = everything(),
                               names_to =  "Sample", values_to = "Time") 

residuals.2H_long <- pivot_longer(as.data.frame(residuals.2H), cols = everything(),
                                  names_to =  "Sample", values_to = "Residuals") %>%
  mutate(Isotope = "2-H")

residuals.17O_long <- pivot_longer(as.data.frame(residuals.17O), cols = everything(),
                                   names_to = "Sample", values_to = "Residuals") %>%
  mutate(Isotope = "17-O")

residuals.2H_long <- residuals.2H_long%>%arrange(Sample)
residuals.2H_long. <- data.frame("Time_mark"=Time_mark, residuals.2H_long)

residuals.17O_long <- residuals.17O_long%>%arrange(Sample)
residuals.17O_long. <- data.frame("Time_mark"=Time_mark, residuals.17O_long)


Timepoint_long <- Timepoint_long%>%arrange(Sample)
Timepoint_long. <- data.frame("Time_mark"=Time_mark, Timepoint_long)


df_y_long_residuals <- bind_rows(residuals.2H_long., residuals.17O_long.)


merged_data_residuals <- merge(df_y_long_residuals, Timepoint_long., by=c("Sample", "Time_mark"))



# Generate plots for each sample
plot_list <- list()
samples <- unique(merged_data_residuals$Sample)

for (sample in samples) {
  sample_data_residuals <- merged_data_residuals %>% filter(Sample == sample)
  
  
  print(sample_data_residuals)
  
  p <- ggplot(data = sample_data_residuals, aes(x = Time, y = Residuals, color = Isotope, shape = Isotope)) +
    geom_point(size=2)+
    scale_color_manual(values=c("darkorange3", "steelblue")) +
    theme_bw(base_size = 12)+
    theme(axis.line = element_line(color='black'),
          plot.background = element_blank(),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_blank())+
    geom_hline(yintercept = 0, linetype="dashed", color="darkgrey")+
    ylab("Residual")+ xlab("Time (days)") + ylim(-0.1,0.1)+
    ggtitle(paste0("Residual plot for ", sample))
  
  print(p)
  plot_list[[sample]] <- p
}


# Exporting plots

setwd("out_dir") # path where we want the plots to be saved, change accordingly
# WARNING: Be aware that plots with the same name and in the same folder will be overwritten!! If this is not desired, please change the term "_v0" in the next lines to a variation, such as "_v1" 

for (sample in samples) {
  file_name <- paste0("Residual plot for ", sample,
                      "_depleted_adjTP_17O_3points", # 🚩change file name! #####
                      ".png",  sep="")
  png(file_name, res = 300, width = 1500, height = 1000)
  print(plot_list[[sample]])
  dev.off()
}

#----------------------------------End------------------------------------------#
