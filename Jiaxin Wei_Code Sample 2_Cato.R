install.packages("rgdal")
library(rgdal)
install.packages("tmap")
library(tmap)
install.packages("spdep")
library(spdep)
install.package("vtable")
library(vtable)

#loading data
nyc <- st_read( "nyc.shp")
names(nyc)

#descriptive statistics
sumtable(data=nyc, vars = c('precinct','borough','offenses','pop',
                             'hispanicpe','whiteperce','blackperce',
                             'asianperce', 'racialhete', 'jewishperc','medincome'))

#exploratory testing
hist(nyc$offenses, main = NULL)
boxplot(nyc$offenses, horizontal = TRUE)

tm_shape(nyc) + tm_fill(col="offenses", style="quantile", n=5, palette="Reds", title="Number of Comlaints", title.size = 8) +
  tm_layout(title="Number of Felony Offenses by Police Precinct in New York City, 2021", title.size = 15)

#generating contiguity
nb <- poly2nb(nyc, queen=TRUE)
lw <- nb2listw(nb, style="W", zero.policy=TRUE)

#testing for spatial dependence
GMoran <- moran.test(nyc$offenses, listw = lw)
GMoran
MplotQ <- moran.plot(nyc$offenses, listw = lw)
LocalQ <- localmoran(x=nyc$seven.majo, listw = lw)
LocalQ
moran.mapQ <- cbind(nyc, LocalQ) # bind results to polygon shapefile
Localmap <- tm_shape(moran.mapQ)+tm_polygons(col="Ii",scale = 2,palette="PiYG",style="quantile")    
Localmap

#a-spatial regression
install.packages("spatialreg")
library(spatialreg)
library(reshape2)
install.packages("readxl")
library(readxl)

nyc_n <- read_excel("nyc.xlsx")

#creating correlation heatmap
install.packages("reshape2")
library(reshape2)

#Creating correlation matrix
install.packages("sjPlot")
library(sjPlot)
install.packages("corrr")
library(corrr)
library(dplyr)
library(ggplot2)
library(reshape2)

#create correlation table
tab_corr(nyc_n[c("hispanicpercent", "whitepercent", "blackpercent", "asianpercent", "otherrace", "racialheterogeneity", "jewishpercent")],
         corr.method = "pearson",
         na.deletion = "pairwise",
         file="nyc_corr.doc")

#create correlation heatmap
var_filtered <- nyc_n[, c(4,9,11,13,17,22,23)]
cormat <- round(x = cor(var_filtered), digits = 2)
melted_cormat <- melt(cormat)
ggheatmap<-ggplot(data = melted_cormat, aes(x=Var1, y=Var2, fill = value)) +
  geom_tile(color = "white")+
  scale_fill_gradient2(low = "blue", high = "red", mid = "white", 
                      midpoint = 0, limit = c(-1,1), space = "Lab", 
                      name="Pearson\nCorrelation") +
  theme_minimal()+ 
  theme(axis.text.x = element_text(angle = 45, vjust = 1, 
                                   size = 12, hjust = 1))+
  coord_fixed()

#add correlation values to the map
ggheatmap+geom_text(aes(Var1, Var2, label = value), color = "black", size = 4) 

#a-spatial poisson model
model.as = glm(offenses ~ pop + hispanicpe + blackperce + asianperce + racialhete + jewishperc + medincome, 
               data = nyc, 
               family="poisson")
summary(model.as)

install.packages("rcompanion")
library(rcompanion)
nagelkerke(model.as)
install.packages("AER")
library(AER)
dispersiontest(model.as) 

#negative binomial model
install.packages("MASS")
library("MASS")
model.nb <- glm.nb(offenses ~ pop + hispanicpe + blackperce + asianperce + racialhete + jewishperc + medincome, 
       data = nyc)
summary(model.nb)

#spatial count modelling
library(spdep)
library(sp)
coords <- st_centroid(st_geometry(nyc), of_largest_polygon=TRUE)
us.nb4<-knearneigh(coords, k=4)
us.nb4<-knn2nb(us.nb4)
us.nb4<-make.sym.nb(us.nb4)
us.wt4<-nb2listw(us.nb4, style="W")

lm.morantest(model.as, listw = us.wt4)
lm.morantest(model.nb, listw = us.wt4)

#mapping residuals
nyc$residuals<-cbind(model.nb.2$residuals)
plot(nyc["residuals"],
     main = "residuals",
     col = heat.colors(100),
     lwd = 0.5)

#spatial count model with a lag of the dependent variable
nyc$lag_offense<-lag.listw(x=us.wt4, var=(nyc$offenses))
model.nb.lag <- glm.nb(offenses ~ lag_offense + pop + hispanicpe + blackperce + asianperce + racialhete + jewishperc + medincome, data = nyc)
summary(model.nb.lag)                         
lm.morantest(model.nb.lag, listw = us.wt4)
