clear all
import excel "C:\Users\tthus\Desktop\26GF_SD\数据\newSD_data26.xlsx", sheet("Sheet1") firstrow clear

save "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", replace
use "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", clear
xtset id year

***稳健性检验 1：替换解释变量（用子指标绿色信贷的Green credit balances GCB 替代 lnSD）
xtreg SD GCB EPD US FDI IPCI CBE, fe  // 固定效应模型


***稳健性检验 2 增加控制变量（增加环境规制强度ERI、IS产业结构 ）
xtreg SD GF EPD US FDI IPCI CBE ERI IS , fe  // 固定效应模型

***稳健性检验 3：改变样本区间（缩短为 2015-2022年，剔除首尾年份）
* 保留2015-2022年样本
keep if year >=2015 & year <=2022
xtreg SD GF EPD US FDI IPCI CBE, fe  // 固定效应模型