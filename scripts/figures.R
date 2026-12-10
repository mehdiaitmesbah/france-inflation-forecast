# Ce fichier utilise les objets créés par analysis.R.
navy <- "#142F49"
teal <- "#00776F"
rust <- "#BA4827"
grey <- "#45617A"
fr <- function(x,n=2) formatC(x,format="f",digits=n,decimal.mark=",")
trend <- function() {
  par(mar=c(3,3,2,1),mgp=c(1.8,.55,0),fg=grey,col.axis=grey)
  plot(years,y,type="n",xlab="",ylab="",axes=FALSE,ylim=c(0,16),xaxs="i")
  abline(h=seq(0,16,4),col="#DEE7EB")
  axis(1,c(seq(1960,2010,10),2023),tick=FALSE)
  axis(2,seq(0,16,4),las=1,tick=FALSE)
  lines(years,y,lwd=2.2,col=teal)
  i <- which.max(y)
  points(years[i],y[i],pch=16,col=rust)
  text(years[i],y[i],paste(years[i]," / ",fr(y[i]),"%"),pos=3,col=rust,font=2,cex=.9)
  title("Inflation annuelle en France (%)",adj=0,col.main=navy)
}
backplot <- function() {
  par(mar=c(3,3,2,1),mgp=c(1.8,.55,0),fg=grey,col.axis=grey)
  x <- rolling$annee
  plot(x,rolling$observe,ylim=c(-.25,6.5),type="n",axes=FALSE,xlab="",ylab="")
  abline(h=0:6,col="#E1E9EF")
  axis(1,c(2004,2008,2012,2016,2020,2023),tick=FALSE)
  axis(2,0:6,las=1,tick=FALSE)
  lines(x,rolling$Naif,lty=2,col=grey,lwd=2)
  lines(x,rolling$AR1,col=rust,lwd=2,type="b",pch=17,cex=.65)
  lines(x,rolling$observe,col=teal,lwd=2.5,type="o",pch=16,cex=.85)
  legend("topleft",c("Taux observé","AR(1) sur les variations","Taux précédent"),
         col=c(teal,rust,grey),lty=c(1,1,2),lwd=2,bty="n",cex=.88)
  title("Prévisions à un an et inflation observée (%)",adj=0,col.main=navy)
}
for (item in c("historique","comparaison")) {
  png(paste0("resultats/",item,".png"),width=1600,height=720,res=155)
  if(item=="historique") trend() else backplot()
  dev.off()
}
png("resultats/diagnostics.png",width=1600,height=1050,res=150)
par(mfrow=c(2,2),mar=c(4,4,3,1),col.main=navy,mgp=c(2.3,.6,0))
hist(y,main="Distribution du taux",xlab="Inflation (%)",ylab="Effectif",col=teal,border="white")
acf(y,12,main="ACF du taux",xlab="Retard (années)",col=navy)
acf(diff(y),12,main="ACF des variations",xlab="Retard (années)",col=navy)
pacf(diff(y),12,main="PACF des variations",xlab="Retard (années)",col=navy,ylab="PACF")
invisible(dev.off())
# Rapport de synthèse en deux pages
pdf("rapport.pdf",width=8.27,height=11.69,title="Inflation en France | Prévision à un an",encoding="ISOLatin1.enc")
page <- function(n,label,heading) {
  par(fig=c(0,1,0,1),mar=rep(0,4),fg=navy)
  plot.new()
  plot.window(c(0,100),c(0,100),xaxs="i",yaxs="i")
  line(94,label,teal,.85,2)
  line(89,heading,navy,1.65,2)
  segments(7,6,93,6,col="#CCDBE2")
  line(3.5,"MEHDI AÏT-MESBAH    /    ÉCONOMIE APPLIQUÉE                                     0"%+%n,grey,.76,2)
}
'%+%' <- function(x,y) paste0(x,y)
line <- function(h,s,color=navy,size=.96,style=1,x=7)
  text(x,h,s,adj=c(0,.5),col=color,cex=size,font=style)
para <- function(h,s) for (a in strwrap(s,width=89)) {line(h,a);h <- h-2.45}
page(1,"SÉRIES TEMPORELLES     /     FRANCE     /     1960-2023","Peut-on prévoir l'inflation à un an ?")
para(83,"Sur 20 prévisions annuelles, reprendre le dernier taux connu donne la plus faible erreur moyenne. Les modèles autorégressifs peinent eux aussi à anticiper les retournements.")
line(46,"64 observations annuelles",teal,1.18,2)
para(42,"La hausse annuelle des prix à la consommation atteint 4,07 % en moyenne, contre une médiane de 2,65 %. Les fortes hausses des années 1970 et du début des années 1980 tirent la moyenne vers le haut. Le taux remonte à 5,22 % en 2022 puis à 4,88 % en 2023.")
para(32,"L'écart-type est de 3,63 points. La moitié centrale des observations se situe entre 1,67 % et 5,35 %. La fréquence annuelle ne permet pas d'étudier une saisonnalité mensuelle.")
line(23,"Pourquoi modéliser les variations ?",teal,1.18,2)
para(19,"Le test de Dickey-Fuller augmenté avec constante et un retard donne -1,83 sur le taux et -5,60 sur sa variation. Au seuil approximatif de -2,9 à 5 %, seule la seconde série permet de rejeter la racine unitaire. Chaque prévision de variation est ajoutée au dernier taux connu.")
line(9,"Source des données : Banque mondiale, FP.CPI.TOTL.ZG, statistiques du FMI.",grey,.81)
par(fig=c(.055,.94,.5,.79),new=TRUE)
trend()
page(2,"VALIDATION TEMPORELLE     /     2004-2023","La référence naïve reste compétitive")
para(83,"Pour chaque année, les modèles sont réestimés sur les seules observations antérieures, à partir de 1960. Les erreurs sont exprimées en points de pourcentage. Un score faible indique une meilleure prévision.")
line(74,"Modèle",grey,.95,2)
line(74,"MAE",grey,.95,2,55)
line(74,"RMSE",grey,.95,2,75)
for(i in 1:4) {
  h <- 74-i*3
  line(h,c("Dernier taux connu","AR(1)","MA(1)","ARMA(1,1)")[i])
  line(h,fr(scores$MAE[i],3),teal,1,2,55)
  line(h,fr(scores$RMSE[i],3),navy,1,1,75)
}
line(30,"Une prévision historique pour 2024",teal,1.17,2)
para(26,"Parmi les trois modèles, AR(1) minimise la MAE rétrospective. Fin 2023, il prévoit 4,85 % pour 2024, avec un intervalle prédictif nominal à 95 % de 1,92 % à 7,78 %. MA(1) minimise l'AIC sur la série complète, avec seulement 0,09 point d'avance sur AR(1).")
para(16,"Le test de Ljung-Box à dix retards ne détecte pas d'autocorrélation résiduelle pour AR(1) (p = 0,65). Shapiro-Wilk rejette la normalité (p < 0,001). La couverture de l'intervalle gaussien reste donc incertaine. Vingt erreurs ne suffisent pas à établir un classement durable.")
par(fig=c(.055,.94,.34,.59),new=TRUE)
backplot()
invisible(dev.off())
