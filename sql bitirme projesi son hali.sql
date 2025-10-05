USE OnlineAlisverisDB;
GO


SELECT COUNT(*) AS MusteriSayisi FROM Musteri;
SELECT COUNT(*) AS UrunSayisi FROM Urun;
SELECT COUNT(*) AS SiparisSayisi FROM Siparis;
SELECT COUNT(*) AS SiparisDetaySayisi FROM Siparis_Detay;


USE OnlineAlisverisDB;
GO
--en çok sipariþ veren 5 müþteri
SELECT TOP 5
  M.MusteriID,
  M.Ad,
  M.Soyad,
  COUNT(S.SiparisID) AS SiparisSayisi
FROM Musteri M
JOIN Siparis S ON M.MusteriID = S.MusteriID
GROUP BY M.MusteriID, M.Ad, M.Soyad
ORDER BY SiparisSayisi DESC, M.Ad;

--en çok satýlan ürünler
SELECT
  U.UrunID,
  U.Ad AS UrunAdi,
  SUM(SD.Adet) AS ToplamAdet
FROM Urun U
JOIN Siparis_Detay SD ON U.UrunID = SD.UrunID
GROUP BY U.UrunID, U.Ad
ORDER BY ToplamAdet DESC;

--en yüksek cirosu olan ürünler
SELECT
  Sa.SaticiID,
  Sa.Ad AS SaticiAdi,
  SUM(SD.Adet * SD.Fiyat) AS Ciro
FROM Satici Sa
JOIN Urun U ON Sa.SaticiID = U.SaticiID
JOIN Siparis_Detay SD ON U.UrunID = SD.UrunID
GROUP BY Sa.SaticiID, Sa.Ad
ORDER BY Ciro DESC;

---þehirlere göre müþteri sayýsý
SELECT
  Sehir,
  COUNT(*) AS MusteriSayisi
FROM Musteri
GROUP BY Sehir
ORDER BY MusteriSayisi DESC;


--kategori bazlý toplam satýþlar
SELECT
  K.KategoriID,
  K.Ad AS KategoriAdi,
  SUM(SD.Adet * SD.Fiyat) AS ToplamSatisTL
FROM Kategori K
JOIN Urun U ON K.KategoriID = U.KategoriID
JOIN Siparis_Detay SD ON U.UrunID = SD.UrunID
GROUP BY K.KategoriID, K.Ad
ORDER BY ToplamSatisTL DESC;

--aylara göre sipariþ sayýsý
SELECT
  YEAR(S.Tarih) AS Yil,
  MONTH(S.Tarih) AS Ay,
  COUNT(*) AS SiparisSayisi
FROM Siparis S
GROUP BY YEAR(S.Tarih), MONTH(S.Tarih)
ORDER BY Yil DESC, Ay DESC;


--sipariþlerde müþteri bilgisi+ürün bilgisi+satýcý bilgisi
SELECT
  S.SiparisID,
  S.Tarih,
  M.MusteriID, M.Ad AS MusteriAd, M.Soyad AS MusteriSoyad,
  SD.SiparisDetayID, SD.Adet, SD.Fiyat,
  U.UrunID, U.Ad AS UrunAdi,
  Sa.SaticiID, Sa.Ad AS SaticiAdi
FROM Siparis S
JOIN Musteri M ON S.MusteriID = M.MusteriID
JOIN Siparis_Detay SD ON S.SiparisID = SD.SiparisID
JOIN Urun U ON SD.UrunID = U.UrunID
JOIN Satici Sa ON U.SaticiID = Sa.SaticiID
ORDER BY S.Tarih DESC, S.SiparisID;


--hiç satýlmamýþ ürünler
SELECT
  U.UrunID,
  U.Ad AS UrunAdi,
  U.Stok
FROM Urun U
LEFT JOIN Siparis_Detay SD ON U.UrunID = SD.UrunID
WHERE SD.SiparisDetayID IS NULL;  -- veya SD.UrunID IS NULL


--hiç sipariþ vermeyen müþteriler
SELECT
  M.MusteriID,
  M.Ad, M.Soyad, M.Email
FROM Musteri M
LEFT JOIN Siparis S ON M.MusteriID = S.MusteriID
WHERE S.SiparisID IS NULL;

--ortalama sipariþ tutarýný geçen müþteriler

WITH SiparisToplam AS (
  SELECT
    S.SiparisID,
    SUM(SD.Adet * SD.Fiyat) AS SiparisToplam
  FROM Siparis S
  JOIN Siparis_Detay SD ON S.SiparisID = SD.SiparisID
  GROUP BY S.SiparisID
)
SELECT ST.SiparisID, ST.SiparisToplam
FROM SiparisToplam ST
WHERE ST.SiparisToplam > (SELECT AVG(SiparisToplam) FROM SiparisToplam)
ORDER BY ST.SiparisToplam DESC;


--en çok kazanç saðlayan 3 kategori

USE OnlineAlisverisDB;
GO

SELECT TOP 3
    K.Ad AS KategoriAdi,
    SUM(SD.Adet * SD.Fiyat) AS ToplamKazanc
FROM Kategori K
JOIN Urun U ON K.KategoriID = U.KategoriID
JOIN Siparis_Detay SD ON U.UrunID = SD.UrunID
GROUP BY K.Ad
ORDER BY ToplamKazanc DESC;


--en az bir kez elektronik alan müþteriler

SELECT DISTINCT
    M.MusteriID,
    M.Ad,
    M.Soyad,
    M.Email,
    M.Sehir
FROM Musteri M
JOIN Siparis S ON M.MusteriID = S.MusteriID
JOIN Siparis_Detay SD ON S.SiparisID = SD.SiparisID
JOIN Urun U ON SD.UrunID = U.UrunID
JOIN Kategori K ON U.KategoriID = K.KategoriID
WHERE K.Ad = 'Elektronik';



