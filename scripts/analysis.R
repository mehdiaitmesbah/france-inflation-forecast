# Inflation française | Réanalyse du projet de M1 de Mehdi Aït-Mesbah
# Exécuter depuis la racine du dépôt. R de base uniquement.
d <- read.csv("data/inflation_france.csv")
stopifnot(all(is.finite(d$inflation_pct)), identical(d$annee,1960:2023))
y <- d$inflation_pct
years <- d$annee
dir.create("resultats",showWarnings=FALSE)
export <- function(x,name) write.csv(x,paste0("resultats/",name,".csv"),row.names=FALSE)
desc <- data.frame(n=length(y),moyenne=mean(y),mediane=median(y),variance=var(y),
                   ecart_type=sd(y),min=min(y),q1=unname(quantile(y,.25)),
                   q3=unname(quantile(y,.75)),max=max(y))
export(desc,"description")
# Dickey-Fuller augmenté avec constante, sans tendance et avec un retard de la différence.
# Le t de la régression se lit avec les seuils Dickey-Fuller, pas ceux de Student.
adf_stat <- function(z) {
  dz <- diff(z)
  niveau <- z[2:(length(z)-1)]
  retard <- head(dz,-1)
  unname(coef(summary(lm(dz[-1] ~ niveau + retard)))["niveau","t value"])
}
adf <- data.frame(serie=c("taux","variation"),statistique=c(adf_stat(y),adf_stat(diff(y))))
export(adf,"stationnarite")
orders <- list(AR1=c(1,0,0),MA1=c(0,0,1),ARMA11=c(1,0,1))
# Pas de dérive imposée au taux. Modéliser ses variations puis revenir en niveau.
fit_one <- function(z,ord) {
  fit <- arima(diff(z),order=ord,include.mean=FALSE,method="ML",
               optim.control=list(maxit=1000))
  if(fit$code!=0) stop("Convergence à vérifier pour ",length(z)," observations")
  fit
}
predict_one <- function(fit,z) {
  f <- predict(fit,n.ahead=1)
  point <- tail(z,1)+as.numeric(f$pred)
  radius <- qnorm(.975)*as.numeric(f$se)
  c(prevision=point,borne_basse=point-radius,borne_haute=point+radius)
}
# Origine glissante, fenêtre croissante, prévisions à un an.
rolling <- do.call(rbind,lapply(which(years>=2004),function(i) {
  past <- y[seq_len(i-1)]
  pred <- sapply(orders,function(o) unname(predict_one(fit_one(past,o),past)[1]))
  data.frame(annee=years[i],observe=y[i],Naif=tail(past,1),as.list(pred))
}))
export(rolling,"retrospective")
scores <- do.call(rbind,lapply(names(rolling)[3:6],function(m) {
  e <- rolling[[m]]-rolling$observe
  data.frame(modele=m,MAE=mean(abs(e)),RMSE=sqrt(mean(e^2)),biais=mean(e))
}))
export(scores,"scores")
fits <- lapply(orders,function(o) fit_one(y,o))
diag_table <- do.call(rbind,lapply(names(fits),function(m) {
  fit <- fits[[m]]
  r <- residuals(fit)
  data.frame(modele=m,AIC=AIC(fit),BIC=BIC(fit),
    Ljung_Box_p=Box.test(r,lag=10,fitdf=length(coef(fit)),type="Ljung-Box")$p.value,
    Shapiro_p=shapiro.test(r)$p.value)
}))
export(diag_table,"diagnostics")
future <- data.frame(modele=names(fits),annee=2024,t(sapply(fits,predict_one,z=y)),row.names=NULL)
export(future,"prevision_2024")
print(list(desc,adf,scores,diag_table,future))
writeLines(capture.output(sessionInfo()),"resultats/session.txt")
source("scripts/figures.R", encoding="UTF-8")
