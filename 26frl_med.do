* 重新开始
clear all
import excel "C:\Users\tthus\Desktop\26GF_SD\数据\newSD_data26.xlsx", sheet("Sheet1") firstrow clear

save "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", replace
use "C:\Users\tthus\Desktop\26GF_SD\stata\newSD_GFindex_SDM_step2_elect_control.dta", clear
xtset id year


***ECS
xtreg SD GF EPD US FDI IPCI CBE, fe

xtreg ECS GF EPD US FDI IPCI CBE, fe

xtreg SD GF EPD US FDI IPCI CBE ECS, fe

***CI
xtreg SD GF EPD US FDI IPCI CBE, fe

xtreg CI GF EPD US FDI IPCI CBE, fe

xtreg SD GF EPD US FDI IPCI CBE CI, fe

**
***UR
xtreg SD GF EPD US FDI IPCI CBE, fe

xtreg UR GF EPD US FDI IPCI CBE, fe

xtreg SD GF EPD US FDI IPCI CBE UR, fe

* 保存回归结果
matrix b2 = e(b)
* 提取回归系数
scalar indirect_effect = b1[1, "GF"] * b2[1, "GTI"]
scalar direct_effect = b2[1, "GF"]
scalar total_effect = direct_effect + indirect_effect
* 显示结果
display "Indirect Effect: " indirect_effect
display "Direct Effect: " direct_effect
display "Total Effect: " total_effect

global mediators ECS CI UR

* 以ECS为例
capture program drop med_ecs
program med_ecs, rclass
    xtreg ECS GF EPD US FDI IPCI CBE ISU ERI, fe
    scalar a = _b[GF]
    
    xtreg SD GF EPD US FDI IPCI CBE ECS ISU ERI, fe
    scalar b = _b[ECS]
    scalar direct = _b[GF]
    
    return scalar indirect = a * b
    return scalar direct = direct
    return scalar total = direct + a * b
end

set seed 12345
bootstrap r(indirect) r(direct) r(total), reps(500): med_ecs
estat boot, bc percentile

* CI中介效应bootstrap
capture program drop med_ci
program med_ci, rclass
    xtreg CI GF EPD US FDI IPCI CBE ERI ISU, fe
    scalar a = _b[GF]
    
    xtreg SD GF EPD US FDI IPCI CBE CI ERI ISU, fe
    scalar b = _b[CI]
    scalar direct = _b[GF]
    
    return scalar indirect = a * b
    return scalar direct = direct
    return scalar total = direct + a * b
end

set seed 12345
bootstrap r(indirect) r(direct) r(total), reps(500): med_ci
estat boot, bc percentile

* UR中介效应bootstrap
capture program drop med_ur
program med_ur, rclass
    xtreg UR GF EPD US FDI IPCI CBE ERI, fe
    scalar a = _b[GF]
    
    xtreg SD GF EPD US FDI IPCI CBE UR ISU ERI, fe
    scalar b = _b[UR]
    scalar direct = _b[GF]
    
    return scalar indirect = a * b
    return scalar direct = direct
    return scalar total = direct + a * b
end

set seed 12345
bootstrap r(indirect) r(direct) r(total), reps(1500): med_ur
estat boot, bc percentile


**双向固定效应模型
* 以ECS为例 - 加入年份固定效应
capture program drop med_ecs_fe
program med_ecs_fe, rclass
    xtreg ECS GF EPD US FDI IPCI CBE i.year, fe
    scalar a = _b[GF]
    
    xtreg SD GF EPD US FDI IPCI CBE ECS i.year, fe
    scalar b = _b[ECS]
    scalar direct = _b[GF]
    
    return scalar indirect = a * b
    return scalar direct = direct
    return scalar total = direct + a * b
end

set seed 12345
bootstrap r(indirect) r(direct) r(total), reps(1500): med_ecs_fe
estat boot, bc percentile



* ------------------------
* 清理旧程序
capture program drop med_ecs_cluster

* 定义中介效应程序
program med_ecs_cluster, rclass
    * 第一阶段：GF -> ECS
    xtreg ECS GF EPD US FDI IPCI CBE, fe cluster(id)
    scalar a = _b[GF]
    
    * 第二阶段：GF + ECS -> SD
    xtreg SD GF EPD US FDI IPCI CBE ECS, fe cluster(id)
    scalar b = _b[ECS]
    scalar direct = _b[GF]
    
    * 计算间接、直接、总效应
    return scalar indirect = a * b
    return scalar direct = direct
    return scalar total = direct + a * b
end

* 设置随机种子
set seed 12345

* Bootstrap 1500 次，保留 cluster 标准误
bootstrap r(indirect) r(direct) r(total), reps(1500) cluster(id): med_ecs_cluster

* 输出偏差校正置信区间
estat bootstrap, bc percentile