cd H:\BaiduSyncdisk\数据分析\环境规制对绿色创新的影响

use rawdata, clear


xtset code year
*变量情况
*--------------------被解释变量: Green_inno---绿色创新--ln(绿色专利授权量+1)
*                      解释变量: Env_reg---环境规制强度--环保词频所在句子的字数占整个政府工作报告总字数的比重
*                      调节变量: Env_uncert---企业面临环境的不确定性
*                      控制变量: Size---企业规模
*                                Age---企业年龄
*                                TobinQ---企业价值创造能力
*                                Roe---企业盈利能力 
*                                Lev---企业负债水平 
*                                Cashflow---企业短期偿债能力 
*                                Growth---企业成长性 
*                                Lnpergdp---经济发展水平
*                                Thirdgdp---产业结构 
*                                FdiGdp---开放程度


*=======================================================
*                  *实证表格----描述性统计
*=======================================================

sum2docx Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev  ///
         Cashflow Growth Lnpergdp Thirdgdp FdiGdp  ///
         using descriptive.docx, replace ///
		 stats(N mean(%9.4f) sd(%9.4f) min(%9.4f) max(%9.4f)) title("表1 描述性统计")	 
shellout descriptive.docx

*=======================================================
*                  *实证表格----基准回归
*=======================================================

reg Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp, cluster(code)
est store FE1
xtscc Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp, fe lag(4)
est store FE2
xtscc Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE3

esttab  FE1 FE2 FE3, replace nogap compress  ///
        scalar(N F p r2_w) b(%6.4f) se(%6.4f) star(* 0.1 ** 0.05 *** 0.01)  ///
		noomit nobase drop(*year*)
		
*导出到word中	
		
reg2docx FE1 FE2 FE3 using 回归结果.docx, replace  ///
         scalars(N r2 r2_w(%9.3f)) drop(*year*)  ///
		 b(%9.3f) se(%7.3f) title("表2 回归结果")  star(* 0.1 ** 0.05 *** 0.01)  ///
		 note("Note: *, **, and *** denote the significance at the 10%, 5%, and 1% levels, respective-ly. Figures in () are Driscoll-Kraay standard errors.") 

		 		 
*=======================================================
*                  *稳健性检验
*=======================================================		 
		 
*替换环境不确定性的衡量指标(根据上市公司披露的MD&A文本，提取指标衡量企业个体面临的经济政策不确定性)		 

gen Envreg_Envuncert2=Env_reg*Env_uncert2

xtscc Green_inno Env_reg Envreg_Envuncert2 Env_uncert2 Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE4


*替换环境规制强度的衡量指标(用排污费)

xtscc Green_inno Env_reg2 Envreg2_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE5

		 
*改变估计方法(泊松最大似然估计)

xtscc Green_inno2 Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE6

*加入行业*年份固定效应
xtscc Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year i.industry_code#i.year, fe lag(4)
est store FE7

*加入省份*年份固定效应
xtscc Green_inno Env_reg Envreg_Envuncert Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year i.pro#i.year, fe lag(8)
est store FE8


esttab  FE4 FE5 FE6 FE7 FE8, replace nogap compress  ///
        scalar(N F p r2_w) b(%6.4f) se(%6.4f) star(* 0.1 ** 0.05 *** 0.01)  ///
		noomit nobase drop(*year*)
		
*导出到word中	
		
reg2docx FE4 FE5 FE6 FE7 FE8 using 回归结果.docx, replace  ///
         scalars(N r2 r2_w(%9.3f)) drop(*year*)  ///
		 b(%9.3f) se(%7.3f) title("表2 回归结果")  star(* 0.1 ** 0.05 *** 0.01)  ///
		 note("Note: *, **, and *** denote the significance at the 10%, 5%, and 1% levels, respectively. Figures in () are Driscoll-Kraay standard errors.") 



*=======================================================
*                  *机制检验
*=======================================================	

*---环境不确定性---融资约束---环境规制与绿色创新之间的关系
preserve
gen Env_reg_SA=Env_reg*SA指数

xtscc SA指数 Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE9

xtscc Green_inno Env_reg Env_reg_SA SA指数 Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE10

restore

*---环境不确定性---企业感受到风险，从而更加谨慎，将资金用于改善经营
preserve

gen Envreg_Envuncert_Risk1=Envreg_Envuncert*Risk1

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_Risk1 Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE11

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_Risk1 Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE12

restore

esttab  FE9 FE10 FE11 FE12, replace nogap compress  ///
        scalar(N F p r2_w) b(%6.4f) se(%6.4f) star(* 0.1 ** 0.05 *** 0.01)  ///
		noomit nobase drop(*year*)
		
*导出到word中	
		
reg2docx FE9 FE10 FE11 FE12 using 回归结果.docx, replace  ///
         scalars(N r2 r2_w(%9.3f)) drop(*year*)  ///
		 b(%9.3f) se(%7.3f) title("表2 回归结果")  star(* 0.1 ** 0.05 *** 0.01)  ///
		 note("Note: *, **, and *** denote the significance at the 10%, 5%, and 1% levels, respectively. Figures in () are Driscoll-Kraay standard errors.") 

		
		
*=======================================================
*                  *异质性分析
*=======================================================	

*---企业规模异质性
preserve

gen Envreg_Envuncert_Size=Envreg_Envuncert*Size

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_Size Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE13

restore

*---资源配置效率异质性
preserve

gen Envreg_Envuncert_Overinvest=Envreg_Envuncert*Overinvest

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_Overinvest Env_uncert Overinvest Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE14

restore

*---企业所有制异质性
preserve

gen Envreg_Envuncert_SOE=Envreg_Envuncert*SOE

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_SOE Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE15

restore

*---行业污染强度异质性
preserve

gen Envreg_Envuncert_Pollution=Envreg_Envuncert*Pollution

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_Pollution Env_uncert Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE16

restore

*---行业竞争程度异质性
preserve

gen Envreg_Envuncert_HHI_A=Envreg_Envuncert*HHI_A

xtscc Green_inno Env_reg Envreg_Envuncert Envreg_Envuncert_HHI_A Env_uncert HHI_A Size Age TobinQ Roe Lev Cashflow Growth Lnpergdp Thirdgdp FdiGdp i.year, fe lag(4)
est store FE17

restore


esttab  FE13 FE14 FE15 FE16 FE17, replace nogap compress  ///
        scalar(N F p r2_w) b(%6.4f) se(%6.4f) star(* 0.1 ** 0.05 *** 0.01)  ///
		noomit nobase drop(*year*)

*导出到word中	
		
reg2docx FE13 FE14 FE15 FE16 FE17 using 回归结果.docx, replace  ///
         scalars(N r2 r2_w(%9.3f)) drop(*year*)  ///
		 b(%9.3f) se(%7.3f) title("表2 回归结果")  star(* 0.1 ** 0.05 *** 0.01)  ///
		 note("Note: *, **, and *** denote the significance at the 10%, 5%, and 1% levels, respectively. Figures in () are Driscoll-Kraay standard errors.") 

		
































