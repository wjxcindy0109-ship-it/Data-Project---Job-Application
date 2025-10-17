import excel "/Users/jiaxinwei/Desktop/Wei 611 Final Project/Wei 611 Data Project_Dataset_2022.12.11.xlsx", sheet("Master Sheet") firstrow

drop V W X Y Z AA AB AC AD AE // drop unwanted variables that were created randomly
drop whitepercent blackpercent asianpercent // drop duplicated variables
rename poveryrate povertyrate
rename Totalpopulation2019 totalpop
label variable totalpop "Total population"
rename whitepercentrounded whiterpercent 
rename blackpercentrounded blackpercent
rename asianpercentrounded asianpercent
rename RacialHeterogeneity racialheterogeneity
rename StateLegislatureControlledby statelegislature
rename GovernorPartyD0R1 governorparty
asdoc pwcorr foreignborn blackpercent asianpercent racialheterogeneity, star(.01) // check for correlations among the demographic variables
encode state, gen(state1) // recode the "state" variable as it causes an error when running the fixed effects model
drop state
order state1, before(year)
rename state1 state

gen popnew = totalpop/100000 // rescale the "population" variable as the Hausman test indicates that the scale of at least one of the coefficients was incompatible with running this test and this is the only variable with an extremely small coefficient. 
order popnew, before(totalpop)
label variable popnew "population by 100,000"
rename popnew pop100000

gen totalviolentcrimes = (violentcrimeper100000people/100000)*totalpop
gen y19=(year == 2019)
gen y20=(year == 2020)

***remove values imported from Excel by accident
replace racialheterogeneity = . in 1459
replace racialheterogeneity = . in 2407
replace racialheterogeneity = . in 2408
replace racialheterogeneity = . in 2409
replace racialheterogeneity = . in 2410
replace racialheterogeneity = . in 2411
replace racialheterogeneity = . in 2412
replace racialheterogeneity = . in 2413
replace racialheterogeneity = . in 2414
replace racialheterogeneity = . in 2415

***Descriptive statistics
outreg2 using x.doc, replace sum(log) keep(pop100000 hatecrimesagainstafricanam hatecrimesagainstasianamer povertyrate unemploymentrate highschoolorhigher youthpopulation foreignborn whiterpercent blackpercent asianpercent racialheterogeneity)
asdoc sum pop100000 hatecrimesagainstafricanam hatecrimesagainstasianamer povertyrate unemploymentrate highschoolorhigher youthpopulation foreignborn whiterpercent blackpercent asianpercent racialheterogeneity

***running model
****FE; Racial Heterogeneity as the Main IV; Hate Crimes Against African American as DV
xtset state year
xtreg hatecrimesagainstafricanam y19 y20 pop100000 povertyrate unemploymentrate highschoolorhigher youthpopulation blackpercent racialheterogeneity totalviolentcrimes, fe
estimates store fixed_effects_1
outreg2 using myreg.doc, replace ctitle(Fixed Effects) addtext(Country FE, YES, Year FE, YES)
****RE; Racial Heterogeneity as the Main IV; Hate Crimes Against African American as DV
xtreg hatecrimesagainstafricanam pop100000 unemploymentrate highschoolorhigher youthpopulation blackpercent racialheterogeneity totalviolentcrimes, re
hausman fixed_effects_1 .
outreg2 using myreg.doc, append ctitle(Random Effects) addtext(Country RE, YES, Year RE, YES)

****FE; foreign born percent as the Main IV; Hate Crimes Against African American as DV
xtreg hatecrimesagainstafricanam pop100000 povertyrate unemploymentrate highschoolorhigher youthpopulation blackpercent foreignborn totalviolentcrimes, fe
estimates store fixed_effects_2
outreg2 using myreg1.doc, replace ctitle(Fixed Effects) addtext(Country FE, YES, Year FE, YES)
****RE; foreign born percent as the Main IV; Hate Crimes Against African American as DV
xtreg hatecrimesagainstafricanam pop100000 povertyrate unemploymentrate highschoolorhigher youthpopulation blackpercent foreignborn totalviolentcrimes, re
hausman fixed_effects_2 .
outreg2 using myreg1.doc, append ctitle(Random Effects) addtext(Country RE, YES, Year RE, YES)

****FE; Racial Heterogeneity as the Main IV; Hate Crimes Against Asian American as DV
xtreg hatecrimesagainstasianamer y20 pop100000 unemploymentrate highschoolorhigher youthpopulation asianpercent racialheterogeneity totalviolentcrimes, fe
estimates store fixed_effects_3
outreg2 using myreg2.doc, replace ctitle(Fixed Effects) addtext(Country FE, YES, Year FE, YES)
****RE; Racial Heterogeneity as the Main IV; Hate Crimes Against Asian American as DV
xtreg hatecrimesagainstasianamer y20 pop100000 unemploymentrate highschoolorhigher youthpopulation asianpercent racialheterogeneity totalviolentcrimes, re
hausman fixed_effects_3 .
outreg2 using myreg2.doc, append ctitle(Random Effects) addtext(Country RE, YES, Year RE, YES)

****FE; foreign born percent as the Main IV; Hate Crimes Against Asian American as DV
xtreg hatecrimesagainstasianamer pop100000 unemploymentrate highschoolorhigher youthpopulation asianpercent foreignborn totalviolentcrimes, fe
estimates store fixed_effects_4
outreg2 using myreg3.doc, replace ctitle(Fixed Effects) addtext(Country FE, YES, Year FE, YES)
****RE; foreign born percent as the Main IV; Hate Crimes Against Asian American as DV
xtreg hatecrimesagainstasianamer pop100000 unemploymentrate highschoolorhigher youthpopulation asianpercent foreignborn totalviolentcrimes, re
hausman fixed_effects_4 .
outreg2 using myreg3.doc, append ctitle(Random Effects) addtext(Country RE, YES, Year RE, YES)
