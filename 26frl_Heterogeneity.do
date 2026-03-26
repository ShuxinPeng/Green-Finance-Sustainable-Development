clear all
import excel "C:\Users\tthus\Desktop\26GF_SD\数据\newSD_data26.xlsx", sheet("Sheet1") firstrow clear
save "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", replace
use "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", clear
xtset id year



* -----------------------------
* 1. 能源依赖度 ECS
* -----------------------------
***ECS异质性  https://chatgpt.com/s/t_69a6e3c9e1b8819184f7fbf62101f397 结果解读
sum ECS, detail
local m_ECS = r(p50)

gen high_ECS = (ECS >= `m_ECS') if !missing(ECS)
label var high_ECS "高ECS组（ECS≥中位数）"

* 低ECS组
xtreg SD GF EPD US FDI IPCI CBE if high_ECS==0, fe
est store low_ECS

* 高ECS组
xtreg SD GF EPD US FDI IPCI CBE if high_ECS==1, fe
est store high_ECS






* 4. 城镇化 UR
**结果解读 https://chatgpt.com/s/t_69a6e518fcf48191b4e43ba4abdd2aad
* -----------------------------
sum UR, detail
local m_UR = r(p50)

gen high_UR = (UR >= `m_UR') if !missing(UR)
label var high_UR "高UR组（UR≥中位数）"

xtreg SD GF EPD US FDI IPCI CBE if high_UR==0, fe
est store low_UR

xtreg SD GF EPD US FDI IPCI CBE if high_UR==1, fe
est store high_UR




* -----------------------------
* 5. 市场化 MKT  https://chatgpt.com/s/t_69a6e5da4d7c81918da94b9c7429dd8a
* -----------------------------
sum MKT, detail
local m_MKT = r(p50)

gen high_MKT = (MKT >= `m_MKT') if !missing(MKT)
label var high_MKT "高MKT组（MKT≥中位数）"

xtreg SD GF EPD US FDI IPCI CBE if high_MKT==0, fe
est store low_MKT

xtreg SD GF EPD US FDI IPCI CBE if high_MKT==1, fe
est store high_MKT




* -----------------------------
* 6. 工业结构 IS  https://chatgpt.com/s/t_69a6e6a0792881919a0c4d901edcc6a0
* -----------------------------
sum ISU, detail
local m_ISU = r(p50)

gen high_ISU = (ISU >= `m_ISU') if !missing(IS)
label var high_ISU "高ISU组（ISU≥中位数）"

xtreg SD GF EPD US FDI IPCI CBE if high_ISU==0, fe
est store low_ISU

xtreg SD GF EPD US FDI IPCI CBE if high_ISU==1, fe
est store high_ISU


*-----------------------------
* 完成


*-------------------------------------------------------------------------
***按地区分
* 1. 生成地区分组变量（根据id匹配东部/中部/西部/东北）
gen region = .  // 初始化地区变量

* 东部地区（原东部 + 原东北：北京、天津、河北、上海、江苏、浙江、福建、山东、广东、海南、辽宁、吉林、黑龙江）
replace region = 1 if id == 1 | id == 2 | id == 3 | id == 9 | id == 10 | ///
                   id == 11 | id == 13 | id == 15 | id == 19 | id == 21 | ///
                   id == 6 | id == 7 | id == 8

* 中部地区（id对应：山西、安徽、江西、河南、湖北、湖南）
replace region = 2 if id == 4 | id == 12 | id == 14 | id == 16 | id == 17 | id == 18

* 西部地区（id对应：内蒙古、广西、重庆、四川、贵州、云南、西藏、陕西、甘肃、青海、宁夏、新疆）
replace region = 3 if id == 5 | id == 20 | id == 22 | id == 23 | id == 24 | id == 25 | ///
                   id == 26 | id == 27 | id == 28 | id == 29 | id == 30 | id == 31

* 标签地区变量（方便解读）
label define region_label 1 "东部地区" 2 "中部地区" 3 "西部地区"
label values region region_label
label var region "地区分组（1=东部，2=中部，3=西部）"

* 2. 分组建模（固定效应模型，控制变量与基准一致）
* 2.1 东部地区（含原东北）
xtreg SD GF EPD US FDI IPCI CBE if region == 1, fe 
est store east  // 存储东部结果

* 2.2 中部地区
xtreg SD GF EPD US FDI IPCI CBE if region == 2, fe 
est store central  // 存储中部结果

* 2.3 西部地区
xtreg SD GF EPD US FDI IPCI CBE if region == 3, fe 
est store west  // 存储西部结果