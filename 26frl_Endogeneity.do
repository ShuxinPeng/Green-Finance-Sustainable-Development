import excel "C:\Users\tthus\Desktop\26GF_SD\数据\newSD_data26.xlsx", sheet("Sheet1") firstrow clear
save "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", replace
use "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_step2_select_med.dta", clear
xtset id year

* 先运行你的FE模型
xtreg SD GF EPD US FDI IPCI CBE, fe
* Wooldridge检验（需下载安装） 检验后发现存在显著的一阶序列相关。
ssc install xtserial
xtserial SD GF EPD US FDI IPCI CBE



**使用多期滞后（最推荐）
**既然存在序列相关，单期滞后可能不够，用两期甚至三期滞后：
* 生成多期滞后
gen L2_GF = L2.GF
gen L3_GF = L3.GF

* 用多期滞后作为IV
ivreg2 SD (GF = L.GF L2.GF L3.GF) EPD US FDI IPCI CBE, robust