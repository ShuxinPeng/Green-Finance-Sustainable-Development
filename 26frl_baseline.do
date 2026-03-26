*26frl最终确定的变量：GF（基于一区文献重新计算的）； 新的SD；control:  EPD US IPCI FDI CBE；med: CI  ECS UR

**导入面板数据
import excel "C:\Users\tthus\Desktop\26GF_SD\数据\newSD_data26.xlsx", sheet("Sheet1") firstrow clear
save "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", replace
use "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", clear
xtset id year


***豪斯曼检验&基准模型选择
xtset id year
xtreg SD GF EPD US FDI IPCI CBE, fe   // 固定效应模型，不使用 vce(cluster province)
est store fe_model  // 存储固定效应模型

xtreg SD GF EPD US FDI IPCI CBE ERI ISU, re   // 随机效应模型，不使用 vce(cluster province)
est store re_model  // 存储随机效应模型

hausman fe_model re_model  // 进行 Hausman 检验

***确立基准回归模型A



**OLS
reg SD GF EPD US FDI IPCI CBE, robust
* 如果想控制年份（但仍是OLS）
reg SD GF EPD US FDI IPCI CBE , robust cluster(id)

// 生成时间趋势变量 t
gen t = year - 2012  // 或者直接用 year，但为了系数好看，通常从1开始
// 如果 year 是 2013-2024，那么 t 就是 1-12
xtreg SD GF EPD US FDI IPCI CBE t, fe

xtreg SD GF EPD US FDI IPCI CBE, fe  // 固定效应模型，不使用 vce(cluster province)

xtreg SD GF EPD US FDI IPCI CBE i.year, fe




* 查看各变量的组内和组间变异
xtsum GF EPD US FDI IPCI CBE SD ECS CI UR




* 计算10年平均值
collapse (mean) SD GF EPD US FDI IPCI CBE, by(id)
* 组间回归
reg SD GF EPD US FDI IPCI CBE, robust
gen t = year - 2014
xtreg SD GF EPD US FDI IPCI CBE t, fe vce(cluster id)
* 设置面板
xtset id year



* 双向固定效应模型 (FE)
xtreg SD GF EPD US FDI IPCI CBE i.year, fe
est store fe_twoway
* 双向随机效应模型 (RE) 
xtreg SD GF EPD US FDI IPCI CBE i.year, re
est store re_twoway

* Hausman检验
hausman fe_twoway re_twoway

testparm i.year

xtreg SD DIF c.GF#c.GF EPD US FDI IPCI CBE i.year, fe