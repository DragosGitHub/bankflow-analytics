-- Loads made-up sample data. No random(), so you get the same rows every time.

BEGIN;

TRUNCATE TABLE payments, transactions, sessions, login_activity, users,
               cbs_account_reference, cbs_customer_reference
    RESTART IDENTITY CASCADE;

CREATE OR REPLACE FUNCTION seeded_value(seed_text TEXT)
RETURNS DOUBLE PRECISION
LANGUAGE SQL
IMMUTABLE STRICT PARALLEL SAFE
AS $fn$
    SELECT (('x' || substr(md5(seed_text), 1, 7))::BIT(28)::INT)::DOUBLE PRECISION
           / 268435456.0;
$fn$;

-- copy of core customers
INSERT INTO cbs_customer_reference
    (customer_id, first_name, last_name, customer_segment, cbs_registration_date)
VALUES
    (1001,'Thierry','Tuyishime','Retail','2023-11-18'), (1002,'Nadine','Nkurunziza','Retail','2023-09-16'), (1003,'Kevine','Murenzi','Retail','2024-10-14'), (1004,'Immaculee','Gatete','Retail','2026-06-21'),
    (1005,'Aimable','Cyusa','SME','2025-06-22'), (1006,'Umutoni','Rukundo','SME','2024-01-04'), (1007,'Fabrice','Karangwa','Retail','2025-05-26'), (1008,'Liliane','Shema','Retail','2025-12-05'),
    (1009,'Placide','Manzi','Retail','2023-03-18'), (1010,'Josiane','Iradukunda','Retail','2026-03-20'), (1011,'Vincent','Byiringiro','Retail','2025-11-04'), (1012,'Ange','Ntirenganya','Retail','2025-09-17'),
    (1013,'Olivier','Kayitesi','Retail','2025-09-27'), (1014,'Grace','Ndayisaba','Retail','2023-08-27'), (1015,'Theogene','Mutesi','Retail','2025-09-28'), (1016,'Solange','Hakizimana','Retail','2023-02-28'),
    (1017,'Samuel','Uwitonze','Retail','2026-03-20'), (1018,'Jeanne','Gasana','Retail','2024-02-27'), (1019,'Patrick','Munyaneza','Retail','2023-10-22'), (1020,'Peace','Kagabo','Retail','2026-03-28'),
    (1021,'Faustin','Rwigema','Retail','2023-08-26'), (1022,'Chantal','Bizimana','SME','2024-08-31'), (1023,'Cedric','Uwimana','Retail','2023-03-11'), (1024,'Consolee','Nsengimana','Retail','2026-01-03'),
    (1025,'Emmanuel','Ingabire','Retail','2024-01-08'), (1026,'Yvonne','Mugisha','Retail','2026-02-19'), (1027,'Damascene','Niyonzima','Retail','2025-02-10'), (1028,'Divine','Uwase','Retail','2025-01-15'),
    (1029,'Innocent','Habimana','Corporate','2024-12-24'), (1030,'Esperance','Mukamana','Retail','2024-11-30'), (1031,'Jean','Tuyishime','Retail','2026-03-14'), (1032,'Beatrice','Nkurunziza','Retail','2024-10-05'),
    (1033,'Herve','Murenzi','Retail','2024-09-19'), (1034,'Claudine','Gatete','SME','2023-01-11'), (1035,'Gilbert','Cyusa','Retail','2023-01-13'), (1036,'Clarisse','Rukundo','SME','2025-09-02'),
    (1037,'Eric','Karangwa','Retail','2023-10-17'), (1038,'Sandrine','Shema','SME','2025-08-17'), (1039,'Bosco','Manzi','Retail','2023-07-24'), (1040,'Aline','Iradukunda','Retail','2025-09-27'),
    (1041,'Thierry','Byiringiro','Retail','2024-12-27'), (1042,'Nadine','Ntirenganya','Retail','2025-01-30'), (1043,'Kevine','Kayitesi','Retail','2023-01-12'), (1044,'Immaculee','Ndayisaba','Retail','2026-03-06'),
    (1045,'Aimable','Mutesi','Retail','2025-12-21'), (1046,'Umutoni','Hakizimana','Retail','2024-02-01'), (1047,'Fabrice','Uwitonze','Retail','2025-11-30'), (1048,'Liliane','Gasana','Retail','2025-05-17'),
    (1049,'Placide','Munyaneza','Retail','2025-06-23'), (1050,'Josiane','Kagabo','Retail','2024-07-17'), (1051,'Vincent','Rwigema','Retail','2023-12-07'), (1052,'Ange','Bizimana','Retail','2025-01-11'),
    (1053,'Olivier','Uwimana','Retail','2023-01-05'), (1054,'Grace','Nsengimana','Corporate','2025-06-07'), (1055,'Theogene','Ingabire','Retail','2024-04-11'), (1056,'Solange','Mugisha','Retail','2025-12-04'),
    (1057,'Samuel','Niyonzima','Retail','2024-02-13'), (1058,'Jeanne','Uwase','Retail','2023-07-21'), (1059,'Patrick','Habimana','SME','2023-04-04'), (1060,'Peace','Mukamana','Retail','2025-07-18'),
    (1061,'Faustin','Tuyishime','Retail','2024-07-27'), (1062,'Chantal','Nkurunziza','Retail','2025-10-10'), (1063,'Cedric','Murenzi','Retail','2026-01-26'), (1064,'Consolee','Gatete','Retail','2026-02-23'),
    (1065,'Emmanuel','Cyusa','Retail','2023-10-05'), (1066,'Yvonne','Rukundo','Retail','2025-01-07'), (1067,'Damascene','Karangwa','Retail','2025-05-20'), (1068,'Divine','Shema','SME','2023-01-12'),
    (1069,'Innocent','Manzi','Retail','2026-02-25'), (1070,'Esperance','Iradukunda','Retail','2023-04-26'), (1071,'Jean','Byiringiro','Retail','2024-02-18'), (1072,'Beatrice','Ntirenganya','SME','2024-11-07'),
    (1073,'Herve','Kayitesi','Retail','2025-05-24'), (1074,'Claudine','Ndayisaba','Retail','2023-08-29'), (1075,'Gilbert','Mutesi','Corporate','2024-04-11'), (1076,'Clarisse','Hakizimana','Retail','2025-07-06'),
    (1077,'Eric','Uwitonze','Retail','2024-03-20'), (1078,'Sandrine','Gasana','Retail','2023-04-22'), (1079,'Bosco','Munyaneza','Retail','2023-07-31'), (1080,'Aline','Kagabo','SME','2024-05-26'),
    (1081,'Thierry','Rwigema','Corporate','2026-05-11'), (1082,'Nadine','Bizimana','Retail','2025-08-05'), (1083,'Kevine','Uwimana','Retail','2023-03-04'), (1084,'Immaculee','Nsengimana','Retail','2025-10-26'),
    (1085,'Aimable','Ingabire','Retail','2024-04-17'), (1086,'Umutoni','Mugisha','Retail','2026-06-28'), (1087,'Fabrice','Niyonzima','Retail','2024-12-12'), (1088,'Liliane','Uwase','Retail','2025-09-17'),
    (1089,'Placide','Habimana','Retail','2024-01-30'), (1090,'Josiane','Mukamana','Retail','2026-04-21'), (1091,'Vincent','Tuyishime','Retail','2024-10-06'), (1092,'Ange','Nkurunziza','Retail','2024-04-18'),
    (1093,'Olivier','Murenzi','SME','2026-04-27'), (1094,'Grace','Gatete','Corporate','2025-06-10'), (1095,'Theogene','Cyusa','SME','2023-05-26'), (1096,'Solange','Rukundo','SME','2026-05-26'),
    (1097,'Samuel','Karangwa','SME','2026-03-10'), (1098,'Jeanne','Shema','Corporate','2023-11-03'), (1099,'Patrick','Manzi','Retail','2023-09-26'), (1100,'Peace','Iradukunda','SME','2025-08-14'),
    (1101,'Faustin','Byiringiro','Retail','2026-06-27'), (1102,'Chantal','Ntirenganya','SME','2025-11-12'), (1103,'Cedric','Kayitesi','SME','2024-04-12'), (1104,'Consolee','Ndayisaba','Retail','2025-05-07'),
    (1105,'Emmanuel','Mutesi','Retail','2024-12-03'), (1106,'Yvonne','Hakizimana','Retail','2024-11-20'), (1107,'Damascene','Uwitonze','Retail','2025-08-09'), (1108,'Divine','Gasana','Corporate','2025-07-13'),
    (1109,'Innocent','Munyaneza','SME','2024-03-22'), (1110,'Esperance','Kagabo','Retail','2026-05-26'), (1111,'Jean','Rwigema','Retail','2024-01-15'), (1112,'Beatrice','Bizimana','SME','2024-07-22'),
    (1113,'Herve','Uwimana','Retail','2025-09-27'), (1114,'Claudine','Nsengimana','Retail','2024-09-29'), (1115,'Gilbert','Ingabire','Retail','2024-04-07'), (1116,'Clarisse','Mugisha','SME','2025-07-26'),
    (1117,'Eric','Niyonzima','SME','2023-04-12'), (1118,'Sandrine','Uwase','Retail','2026-02-09'), (1119,'Bosco','Habimana','Retail','2024-08-31'), (1120,'Aline','Mukamana','Retail','2023-08-18'),
    (1121,'Thierry','Tuyishime','Retail','2026-04-12'), (1122,'Nadine','Nkurunziza','Retail','2023-11-03'), (1123,'Kevine','Murenzi','Retail','2024-11-08'), (1124,'Immaculee','Gatete','Retail','2024-11-14'),
    (1125,'Aimable','Cyusa','Retail','2026-02-19'), (1126,'Umutoni','Rukundo','SME','2024-07-03'), (1127,'Fabrice','Karangwa','Retail','2025-11-19'), (1128,'Liliane','Shema','Retail','2024-03-13'),
    (1129,'Placide','Manzi','SME','2025-10-14'), (1130,'Josiane','Iradukunda','Retail','2025-03-13'), (1131,'Vincent','Byiringiro','Retail','2023-02-18'), (1132,'Ange','Ntirenganya','Retail','2025-03-01'),
    (1133,'Olivier','Kayitesi','Retail','2024-06-12'), (1134,'Grace','Ndayisaba','Retail','2024-07-13'), (1135,'Theogene','Mutesi','SME','2025-10-23'), (1136,'Solange','Hakizimana','Retail','2024-07-27'),
    (1137,'Samuel','Uwitonze','SME','2023-11-21'), (1138,'Jeanne','Gasana','Retail','2023-10-02'), (1139,'Patrick','Munyaneza','Retail','2026-01-12'), (1140,'Peace','Kagabo','Corporate','2023-05-24'),
    (1141,'Faustin','Rwigema','SME','2025-09-02'), (1142,'Chantal','Bizimana','Retail','2025-12-30'), (1143,'Cedric','Uwimana','Retail','2023-07-17'), (1144,'Consolee','Nsengimana','Corporate','2024-05-31'),
    (1145,'Emmanuel','Ingabire','SME','2024-11-09'), (1146,'Yvonne','Mugisha','Corporate','2025-05-17'), (1147,'Damascene','Niyonzima','Retail','2025-12-26'), (1148,'Divine','Uwase','Retail','2024-07-26'),
    (1149,'Innocent','Habimana','Retail','2024-04-22'), (1150,'Esperance','Mukamana','SME','2024-05-20'), (1151,'Jean','Tuyishime','Retail','2025-07-21'), (1152,'Beatrice','Nkurunziza','Retail','2024-10-02'),
    (1153,'Herve','Murenzi','SME','2025-03-04'), (1154,'Claudine','Gatete','Retail','2025-02-17'), (1155,'Gilbert','Cyusa','Retail','2025-12-18'), (1156,'Clarisse','Rukundo','Retail','2025-09-30'),
    (1157,'Eric','Karangwa','Retail','2023-02-19'), (1158,'Sandrine','Shema','SME','2025-08-27'), (1159,'Bosco','Manzi','Retail','2024-12-07'), (1160,'Aline','Iradukunda','SME','2024-06-09'),
    (1161,'Thierry','Byiringiro','SME','2023-05-05'), (1162,'Nadine','Ntirenganya','Retail','2024-06-01'), (1163,'Kevine','Kayitesi','Retail','2026-05-05'), (1164,'Immaculee','Ndayisaba','Retail','2023-04-29'),
    (1165,'Aimable','Mutesi','Retail','2024-02-20'), (1166,'Umutoni','Hakizimana','Retail','2025-04-07'), (1167,'Fabrice','Uwitonze','Retail','2026-04-19'), (1168,'Liliane','Gasana','Retail','2023-08-30'),
    (1169,'Placide','Munyaneza','Retail','2024-09-06'), (1170,'Josiane','Kagabo','Retail','2025-02-04'), (1171,'Vincent','Rwigema','Retail','2023-11-09'), (1172,'Ange','Bizimana','Corporate','2023-03-16'),
    (1173,'Olivier','Uwimana','SME','2026-02-18'), (1174,'Grace','Nsengimana','Retail','2025-11-25'), (1175,'Theogene','Ingabire','Retail','2023-07-04'), (1176,'Solange','Mugisha','Retail','2023-10-29'),
    (1177,'Samuel','Niyonzima','SME','2025-11-21'), (1178,'Jeanne','Uwase','SME','2026-04-03'), (1179,'Patrick','Habimana','SME','2023-12-28'), (1180,'Peace','Mukamana','Retail','2023-04-15'),
    (1181,'Faustin','Tuyishime','Retail','2026-02-05'), (1182,'Chantal','Nkurunziza','Retail','2024-04-28'), (1183,'Cedric','Murenzi','Retail','2024-10-04'), (1184,'Consolee','Gatete','Retail','2026-03-20'),
    (1185,'Emmanuel','Cyusa','Retail','2024-02-29'), (1186,'Yvonne','Rukundo','Retail','2025-03-19'), (1187,'Damascene','Karangwa','SME','2026-04-15'), (1188,'Divine','Shema','Retail','2024-05-23'),
    (1189,'Innocent','Manzi','SME','2023-03-21'), (1190,'Esperance','Iradukunda','Retail','2026-05-15'), (1191,'Jean','Byiringiro','Retail','2024-10-30'), (1192,'Beatrice','Ntirenganya','Retail','2024-09-09'),
    (1193,'Herve','Kayitesi','Retail','2024-06-21'), (1194,'Claudine','Ndayisaba','Retail','2024-09-09'), (1195,'Gilbert','Mutesi','Retail','2025-03-14'), (1196,'Clarisse','Hakizimana','Retail','2026-01-04'),
    (1197,'Eric','Uwitonze','Retail','2023-07-19'), (1198,'Sandrine','Gasana','SME','2025-03-15'), (1199,'Bosco','Munyaneza','Retail','2023-04-05'), (1200,'Aline','Kagabo','Retail','2023-08-29'),
    (1201,'Thierry','Rwigema','Retail','2024-05-18'), (1202,'Nadine','Bizimana','SME','2025-08-19'), (1203,'Kevine','Uwimana','Retail','2024-02-28'), (1204,'Immaculee','Nsengimana','SME','2026-06-01'),
    (1205,'Aimable','Ingabire','SME','2025-10-06'), (1206,'Umutoni','Mugisha','Retail','2023-09-25'), (1207,'Fabrice','Niyonzima','Retail','2026-02-21'), (1208,'Liliane','Uwase','Retail','2023-05-04'),
    (1209,'Placide','Habimana','Retail','2026-02-15'), (1210,'Josiane','Mukamana','Retail','2025-04-06'), (1211,'Vincent','Tuyishime','SME','2023-12-19'), (1212,'Ange','Nkurunziza','SME','2025-04-24'),
    (1213,'Olivier','Murenzi','SME','2023-01-25'), (1214,'Grace','Gatete','Retail','2023-12-02'), (1215,'Theogene','Cyusa','Retail','2023-03-23'), (1216,'Solange','Rukundo','Corporate','2025-09-16'),
    (1217,'Samuel','Karangwa','Corporate','2024-07-09'), (1218,'Jeanne','Shema','Retail','2026-05-22'), (1219,'Patrick','Manzi','Retail','2024-06-14'), (1220,'Peace','Iradukunda','Retail','2024-03-26'),
    (1221,'Faustin','Byiringiro','Retail','2025-09-24'), (1222,'Chantal','Ntirenganya','Retail','2025-04-27'), (1223,'Cedric','Kayitesi','Retail','2026-01-30'), (1224,'Consolee','Ndayisaba','Retail','2024-01-27'),
    (1225,'Emmanuel','Mutesi','Retail','2023-11-10'), (1226,'Yvonne','Hakizimana','Retail','2025-06-04'), (1227,'Damascene','Uwitonze','Corporate','2024-06-08'), (1228,'Divine','Gasana','Retail','2025-06-25'),
    (1229,'Innocent','Munyaneza','Retail','2023-01-01'), (1230,'Esperance','Kagabo','Retail','2024-11-15'), (1231,'Jean','Rwigema','SME','2023-07-31'), (1232,'Beatrice','Bizimana','Retail','2023-04-15'),
    (1233,'Herve','Uwimana','Retail','2023-10-07'), (1234,'Claudine','Nsengimana','Retail','2025-05-17'), (1235,'Gilbert','Ingabire','Corporate','2026-05-23'), (1236,'Clarisse','Mugisha','Retail','2023-09-06'),
    (1237,'Eric','Niyonzima','Retail','2023-03-26'), (1238,'Sandrine','Uwase','Retail','2023-04-10'), (1239,'Bosco','Habimana','SME','2024-10-14'), (1240,'Aline','Mukamana','Retail','2025-07-04'),
    (1241,'Thierry','Tuyishime','SME','2023-07-06'), (1242,'Nadine','Nkurunziza','Retail','2023-09-24'), (1243,'Kevine','Murenzi','SME','2024-11-05'), (1244,'Immaculee','Gatete','Retail','2025-07-07'),
    (1245,'Aimable','Cyusa','SME','2023-08-29'), (1246,'Umutoni','Rukundo','Corporate','2023-11-17'), (1247,'Fabrice','Karangwa','Retail','2024-11-18'), (1248,'Liliane','Shema','SME','2025-12-10'),
    (1249,'Placide','Manzi','Retail','2024-06-16'), (1250,'Josiane','Iradukunda','Retail','2025-02-03'), (1251,'Vincent','Byiringiro','Retail','2025-06-26'), (1252,'Ange','Ntirenganya','Retail','2023-09-10'),
    (1253,'Olivier','Kayitesi','Retail','2024-01-25'), (1254,'Grace','Ndayisaba','Retail','2025-02-04'), (1255,'Theogene','Mutesi','Retail','2023-11-30'), (1256,'Solange','Hakizimana','Retail','2023-02-20'),
    (1257,'Samuel','Uwitonze','SME','2024-04-04'), (1258,'Jeanne','Gasana','Retail','2025-04-13'), (1259,'Patrick','Munyaneza','Retail','2023-01-30'), (1260,'Peace','Kagabo','Retail','2023-06-17'),
    (1261,'Faustin','Rwigema','Retail','2023-11-01'), (1262,'Chantal','Bizimana','SME','2026-03-02'), (1263,'Cedric','Uwimana','Retail','2023-08-24'), (1264,'Consolee','Nsengimana','SME','2024-11-13'),
    (1265,'Emmanuel','Ingabire','Retail','2024-04-02'), (1266,'Yvonne','Mugisha','Retail','2023-02-01'), (1267,'Damascene','Niyonzima','Retail','2024-06-02'), (1268,'Divine','Uwase','Retail','2023-04-09'),
    (1269,'Innocent','Habimana','Retail','2025-04-09'), (1270,'Esperance','Mukamana','Retail','2024-03-16'), (1271,'Jean','Tuyishime','Retail','2024-01-17'), (1272,'Beatrice','Nkurunziza','SME','2026-03-04'),
    (1273,'Herve','Murenzi','SME','2025-03-31'), (1274,'Claudine','Gatete','Retail','2025-07-06'), (1275,'Gilbert','Cyusa','SME','2023-04-27'), (1276,'Clarisse','Rukundo','SME','2025-08-16'),
    (1277,'Eric','Karangwa','Retail','2026-05-23'), (1278,'Sandrine','Shema','Retail','2026-03-06'), (1279,'Bosco','Manzi','SME','2025-01-12'), (1280,'Aline','Iradukunda','SME','2023-12-09'),
    (1281,'Thierry','Byiringiro','Retail','2024-07-16'), (1282,'Nadine','Ntirenganya','Retail','2025-03-25'), (1283,'Kevine','Kayitesi','SME','2023-05-29'), (1284,'Immaculee','Ndayisaba','Retail','2023-02-08'),
    (1285,'Aimable','Mutesi','Retail','2023-11-05'), (1286,'Umutoni','Hakizimana','Retail','2025-06-30'), (1287,'Fabrice','Uwitonze','Retail','2026-05-25'), (1288,'Liliane','Gasana','Retail','2024-07-31'),
    (1289,'Placide','Munyaneza','Retail','2023-07-03'), (1290,'Josiane','Kagabo','SME','2024-09-03'), (1291,'Vincent','Rwigema','SME','2024-01-30'), (1292,'Ange','Bizimana','Retail','2026-01-28'),
    (1293,'Olivier','Uwimana','Retail','2025-01-02'), (1294,'Grace','Nsengimana','SME','2023-08-24'), (1295,'Theogene','Ingabire','SME','2023-11-27'), (1296,'Solange','Mugisha','SME','2025-01-06'),
    (1297,'Samuel','Niyonzima','Retail','2025-05-02'), (1298,'Jeanne','Uwase','Retail','2023-06-30'), (1299,'Patrick','Habimana','SME','2024-10-28'), (1300,'Peace','Mukamana','Retail','2023-04-19'),
    (1301,'Faustin','Tuyishime','Retail','2026-06-14'), (1302,'Chantal','Nkurunziza','SME','2023-04-04'), (1303,'Cedric','Murenzi','Retail','2025-09-13'), (1304,'Consolee','Gatete','Retail','2026-02-12'),
    (1305,'Emmanuel','Cyusa','Retail','2024-09-12'), (1306,'Yvonne','Rukundo','Retail','2026-06-26'), (1307,'Damascene','Karangwa','Retail','2023-05-12'), (1308,'Divine','Shema','Corporate','2024-07-09'),
    (1309,'Innocent','Manzi','Retail','2026-02-21'), (1310,'Esperance','Iradukunda','Retail','2025-09-13'), (1311,'Jean','Byiringiro','SME','2025-03-12'), (1312,'Beatrice','Ntirenganya','Retail','2023-09-14'),
    (1313,'Herve','Kayitesi','Retail','2026-05-13'), (1314,'Claudine','Ndayisaba','Retail','2024-12-25'), (1315,'Gilbert','Mutesi','Retail','2025-02-26'), (1316,'Clarisse','Hakizimana','Corporate','2024-01-27'),
    (1317,'Eric','Uwitonze','Corporate','2023-05-27'), (1318,'Sandrine','Gasana','Retail','2025-08-28'), (1319,'Bosco','Munyaneza','Retail','2025-03-23'), (1320,'Aline','Kagabo','Retail','2025-11-28'),
    (1321,'Thierry','Rwigema','Retail','2024-01-27'), (1322,'Nadine','Bizimana','Retail','2023-12-14'), (1323,'Kevine','Uwimana','Retail','2024-03-27'), (1324,'Immaculee','Nsengimana','Retail','2023-09-07'),
    (1325,'Aimable','Ingabire','Retail','2023-05-07'), (1326,'Umutoni','Mugisha','SME','2025-05-22'), (1327,'Fabrice','Niyonzima','Corporate','2024-01-14'), (1328,'Liliane','Uwase','Retail','2024-08-14'),
    (1329,'Placide','Habimana','Retail','2024-04-07'), (1330,'Josiane','Mukamana','Retail','2025-05-30'), (1331,'Vincent','Tuyishime','Retail','2023-05-22'), (1332,'Ange','Nkurunziza','Corporate','2024-03-12'),
    (1333,'Olivier','Murenzi','Corporate','2026-01-10'), (1334,'Grace','Gatete','Retail','2023-01-27'), (1335,'Theogene','Cyusa','Retail','2024-01-01'), (1336,'Solange','Rukundo','Retail','2025-03-26'),
    (1337,'Samuel','Karangwa','Retail','2025-03-07'), (1338,'Jeanne','Shema','Retail','2024-03-22'), (1339,'Patrick','Manzi','Retail','2025-11-20'), (1340,'Peace','Iradukunda','Retail','2024-10-10'),
    (1341,'Faustin','Byiringiro','Corporate','2024-12-01'), (1342,'Chantal','Ntirenganya','Retail','2026-04-09'), (1343,'Cedric','Kayitesi','SME','2023-11-06'), (1344,'Consolee','Ndayisaba','Retail','2025-02-04'),
    (1345,'Emmanuel','Mutesi','Retail','2024-06-05'), (1346,'Yvonne','Hakizimana','Retail','2024-10-09'), (1347,'Damascene','Uwitonze','Corporate','2023-11-03'), (1348,'Divine','Gasana','Retail','2023-11-25'),
    (1349,'Innocent','Munyaneza','Retail','2024-02-14'), (1350,'Esperance','Kagabo','Retail','2025-09-15'), (1351,'Jean','Rwigema','Retail','2025-06-19'), (1352,'Beatrice','Bizimana','Retail','2024-10-15'),
    (1353,'Herve','Uwimana','Retail','2024-04-25'), (1354,'Claudine','Nsengimana','Retail','2023-01-28'), (1355,'Gilbert','Ingabire','Retail','2023-04-11'), (1356,'Clarisse','Mugisha','Retail','2026-05-30'),
    (1357,'Eric','Niyonzima','SME','2025-04-16'), (1358,'Sandrine','Uwase','SME','2024-08-11'), (1359,'Bosco','Habimana','Retail','2025-12-27'), (1360,'Aline','Mukamana','SME','2025-06-05'),
    (1361,'Thierry','Tuyishime','Retail','2024-06-27'), (1362,'Nadine','Nkurunziza','Retail','2024-07-01'), (1363,'Kevine','Murenzi','Retail','2024-11-30'), (1364,'Immaculee','Gatete','Retail','2023-12-08'),
    (1365,'Aimable','Cyusa','Corporate','2023-05-29'), (1366,'Umutoni','Rukundo','Retail','2023-09-22'), (1367,'Fabrice','Karangwa','Retail','2024-02-10'), (1368,'Liliane','Shema','Retail','2026-04-30'),
    (1369,'Placide','Manzi','Retail','2025-07-19'), (1370,'Josiane','Iradukunda','Retail','2023-02-18'), (1371,'Vincent','Byiringiro','SME','2023-06-22'), (1372,'Ange','Ntirenganya','SME','2024-07-08'),
    (1373,'Olivier','Kayitesi','Corporate','2025-06-17'), (1374,'Grace','Ndayisaba','Retail','2023-12-25'), (1375,'Theogene','Mutesi','Corporate','2024-11-22'), (1376,'Solange','Hakizimana','Retail','2025-09-27'),
    (1377,'Samuel','Uwitonze','Retail','2025-01-19'), (1378,'Jeanne','Gasana','SME','2025-09-03'), (1379,'Patrick','Munyaneza','Retail','2025-02-13'), (1380,'Peace','Kagabo','Retail','2024-01-26'),
    (1381,'Faustin','Rwigema','Retail','2024-05-24'), (1382,'Chantal','Bizimana','SME','2024-01-12'), (1383,'Cedric','Uwimana','Corporate','2024-09-16'), (1384,'Consolee','Nsengimana','Retail','2026-06-04'),
    (1385,'Emmanuel','Ingabire','Retail','2024-10-14'), (1386,'Yvonne','Mugisha','SME','2024-12-25'), (1387,'Damascene','Niyonzima','Retail','2026-02-01'), (1388,'Divine','Uwase','SME','2025-01-18'),
    (1389,'Innocent','Habimana','SME','2025-04-06'), (1390,'Esperance','Mukamana','Retail','2023-01-04'), (1391,'Jean','Tuyishime','Retail','2026-02-11'), (1392,'Beatrice','Nkurunziza','Retail','2024-07-23'),
    (1393,'Herve','Murenzi','SME','2023-07-15'), (1394,'Claudine','Gatete','Corporate','2024-11-26'), (1395,'Gilbert','Cyusa','Retail','2024-05-16'), (1396,'Clarisse','Rukundo','Retail','2026-03-04'),
    (1397,'Eric','Karangwa','Retail','2026-05-24'), (1398,'Sandrine','Shema','Retail','2024-01-07'), (1399,'Bosco','Manzi','Retail','2023-01-20'), (1400,'Aline','Iradukunda','Retail','2025-10-20'),
    (1401,'Thierry','Byiringiro','Retail','2026-06-16'), (1402,'Nadine','Ntirenganya','Retail','2023-12-27'), (1403,'Kevine','Kayitesi','SME','2025-08-25'), (1404,'Immaculee','Ndayisaba','Retail','2023-10-12'),
    (1405,'Aimable','Mutesi','Retail','2023-02-11'), (1406,'Umutoni','Hakizimana','Retail','2025-04-03'), (1407,'Fabrice','Uwitonze','Retail','2025-06-09'), (1408,'Liliane','Gasana','Retail','2025-10-12'),
    (1409,'Placide','Munyaneza','Corporate','2024-02-28'), (1410,'Josiane','Kagabo','Retail','2023-05-01'), (1411,'Vincent','Rwigema','Retail','2024-02-12'), (1412,'Ange','Bizimana','Retail','2025-05-23'),
    (1413,'Olivier','Uwimana','Retail','2024-05-21'), (1414,'Grace','Nsengimana','Retail','2023-07-18'), (1415,'Theogene','Ingabire','Retail','2024-08-16'), (1416,'Solange','Mugisha','Retail','2025-12-23'),
    (1417,'Samuel','Niyonzima','Retail','2025-06-25'), (1418,'Jeanne','Uwase','Retail','2025-04-24'), (1419,'Patrick','Habimana','Retail','2026-02-25'), (1420,'Peace','Mukamana','Corporate','2024-01-07'),
    (1421,'Faustin','Tuyishime','Corporate','2023-09-24'), (1422,'Chantal','Nkurunziza','Retail','2025-11-11'), (1423,'Cedric','Murenzi','Retail','2024-05-01'), (1424,'Consolee','Gatete','Retail','2025-11-25'),
    (1425,'Emmanuel','Cyusa','Retail','2024-11-14'), (1426,'Yvonne','Rukundo','Retail','2026-05-05'), (1427,'Damascene','Karangwa','Retail','2023-06-03'), (1428,'Divine','Shema','Corporate','2024-07-06'),
    (1429,'Innocent','Manzi','SME','2025-04-27'), (1430,'Esperance','Iradukunda','Corporate','2024-12-20'), (1431,'Jean','Byiringiro','Retail','2025-06-21'), (1432,'Beatrice','Ntirenganya','SME','2025-09-22'),
    (1433,'Herve','Kayitesi','Corporate','2024-07-08'), (1434,'Claudine','Ndayisaba','SME','2026-05-16'), (1435,'Gilbert','Mutesi','Retail','2024-06-10'), (1436,'Clarisse','Hakizimana','Retail','2025-02-12'),
    (1437,'Eric','Uwitonze','SME','2025-05-20'), (1438,'Sandrine','Gasana','Retail','2025-11-29'), (1439,'Bosco','Munyaneza','Retail','2025-10-26'), (1440,'Aline','Kagabo','Corporate','2023-06-19'),
    (1441,'Thierry','Rwigema','Retail','2023-05-25'), (1442,'Nadine','Bizimana','Corporate','2026-03-02'), (1443,'Kevine','Uwimana','Retail','2023-10-22'), (1444,'Immaculee','Nsengimana','Retail','2025-09-09'),
    (1445,'Aimable','Ingabire','Corporate','2024-07-28'), (1446,'Umutoni','Mugisha','SME','2024-10-29'), (1447,'Fabrice','Niyonzima','Retail','2024-04-20'), (1448,'Liliane','Uwase','Retail','2024-05-28'),
    (1449,'Placide','Habimana','Retail','2025-09-04'), (1450,'Josiane','Mukamana','Retail','2023-09-01'), (1451,'Vincent','Tuyishime','Retail','2023-08-29'), (1452,'Ange','Nkurunziza','Retail','2023-03-22'),
    (1453,'Olivier','Murenzi','Retail','2025-08-13'), (1454,'Grace','Gatete','Retail','2023-06-05'), (1455,'Theogene','Cyusa','Retail','2023-12-23'), (1456,'Solange','Rukundo','Retail','2023-11-21'),
    (1457,'Samuel','Karangwa','Retail','2023-01-16'), (1458,'Jeanne','Shema','Retail','2023-05-23'), (1459,'Patrick','Manzi','Retail','2023-03-02'), (1460,'Peace','Iradukunda','Retail','2024-05-20'),
    (1461,'Faustin','Byiringiro','Retail','2025-02-16'), (1462,'Chantal','Ntirenganya','Retail','2024-06-26'), (1463,'Cedric','Kayitesi','SME','2023-06-18'), (1464,'Consolee','Ndayisaba','Retail','2026-05-22'),
    (1465,'Emmanuel','Mutesi','Retail','2025-02-21'), (1466,'Yvonne','Hakizimana','Retail','2024-02-16'), (1467,'Damascene','Uwitonze','Corporate','2025-03-08'), (1468,'Divine','Gasana','SME','2024-12-01'),
    (1469,'Innocent','Munyaneza','SME','2023-01-17'), (1470,'Esperance','Kagabo','SME','2023-12-18'), (1471,'Jean','Rwigema','Retail','2023-08-10'), (1472,'Beatrice','Bizimana','Retail','2023-11-20'),
    (1473,'Herve','Uwimana','SME','2025-02-23'), (1474,'Claudine','Nsengimana','Retail','2025-10-06'), (1475,'Gilbert','Ingabire','SME','2023-05-08'), (1476,'Clarisse','Mugisha','SME','2024-03-23'),
    (1477,'Eric','Niyonzima','Corporate','2025-07-15'), (1478,'Sandrine','Uwase','Retail','2024-11-27'), (1479,'Bosco','Habimana','SME','2025-11-26'), (1480,'Aline','Mukamana','Retail','2024-06-11'),
    (1481,'Thierry','Tuyishime','Retail','2025-08-28'), (1482,'Nadine','Nkurunziza','Retail','2025-12-25'), (1483,'Kevine','Murenzi','Retail','2024-06-16'), (1484,'Immaculee','Gatete','Retail','2023-07-31'),
    (1485,'Aimable','Cyusa','Corporate','2023-05-29'), (1486,'Umutoni','Rukundo','SME','2026-05-05'), (1487,'Fabrice','Karangwa','Retail','2026-01-29'), (1488,'Liliane','Shema','Retail','2023-05-19'),
    (1489,'Placide','Manzi','SME','2025-01-06'), (1490,'Josiane','Iradukunda','SME','2025-09-04'), (1491,'Vincent','Byiringiro','Retail','2025-02-11'), (1492,'Ange','Ntirenganya','Retail','2023-08-08'),
    (1493,'Olivier','Kayitesi','Retail','2024-11-25'), (1494,'Grace','Ndayisaba','Retail','2023-09-14'), (1495,'Theogene','Mutesi','Retail','2026-01-17'), (1496,'Solange','Hakizimana','Retail','2026-04-24'),
    (1497,'Samuel','Uwitonze','Retail','2025-03-30'), (1498,'Jeanne','Gasana','Retail','2025-07-14'), (1499,'Patrick','Munyaneza','SME','2026-06-14'), (1500,'Peace','Kagabo','Retail','2023-07-14'),
    (1501,'Faustin','Rwigema','Retail','2025-12-18'), (1502,'Chantal','Bizimana','Retail','2025-08-23'), (1503,'Cedric','Uwimana','Retail','2023-12-26'), (1504,'Consolee','Nsengimana','Retail','2024-06-09'),
    (1505,'Emmanuel','Ingabire','Corporate','2025-09-13'), (1506,'Yvonne','Mugisha','Retail','2024-09-04'), (1507,'Damascene','Niyonzima','Retail','2023-03-02'), (1508,'Divine','Uwase','Retail','2024-06-18'),
    (1509,'Innocent','Habimana','Retail','2026-03-20'), (1510,'Esperance','Mukamana','Retail','2025-06-01'), (1511,'Jean','Tuyishime','Retail','2025-10-02'), (1512,'Beatrice','Nkurunziza','Retail','2024-10-21'),
    (1513,'Herve','Murenzi','SME','2025-08-12'), (1514,'Claudine','Gatete','Retail','2024-10-11'), (1515,'Gilbert','Cyusa','Retail','2023-05-26'), (1516,'Clarisse','Rukundo','SME','2023-12-20'),
    (1517,'Eric','Karangwa','Retail','2026-02-13'), (1518,'Sandrine','Shema','Retail','2024-09-07'), (1519,'Bosco','Manzi','Retail','2025-07-25'), (1520,'Aline','Iradukunda','SME','2023-02-02'),
    (1521,'Thierry','Byiringiro','Retail','2023-09-07'), (1522,'Nadine','Ntirenganya','Retail','2023-04-21'), (1523,'Kevine','Kayitesi','Retail','2024-03-25'), (1524,'Immaculee','Ndayisaba','Retail','2024-01-09'),
    (1525,'Aimable','Mutesi','Retail','2025-10-06'), (1526,'Umutoni','Hakizimana','Retail','2026-05-16'), (1527,'Fabrice','Uwitonze','Retail','2023-11-12'), (1528,'Liliane','Gasana','Retail','2025-07-23'),
    (1529,'Placide','Munyaneza','Retail','2026-04-28'), (1530,'Josiane','Kagabo','Retail','2025-06-10'), (1531,'Vincent','Rwigema','Corporate','2024-02-12'), (1532,'Ange','Bizimana','Retail','2024-02-13'),
    (1533,'Olivier','Uwimana','Retail','2024-05-13'), (1534,'Grace','Nsengimana','Retail','2026-03-25'), (1535,'Theogene','Ingabire','Retail','2024-12-08'), (1536,'Solange','Mugisha','Retail','2024-04-29'),
    (1537,'Samuel','Niyonzima','Retail','2023-09-25'), (1538,'Jeanne','Uwase','Retail','2023-04-09'), (1539,'Patrick','Habimana','Retail','2025-05-05'), (1540,'Peace','Mukamana','Retail','2025-03-25'),
    (1541,'Faustin','Tuyishime','Retail','2025-07-26'), (1542,'Chantal','Nkurunziza','Retail','2026-05-03'), (1543,'Cedric','Murenzi','Corporate','2024-02-26'), (1544,'Consolee','Gatete','SME','2025-07-10'),
    (1545,'Emmanuel','Cyusa','Retail','2024-10-15'), (1546,'Yvonne','Rukundo','Retail','2023-11-05'), (1547,'Damascene','Karangwa','SME','2023-01-06'), (1548,'Divine','Shema','Retail','2025-05-07'),
    (1549,'Innocent','Manzi','Retail','2024-11-11'), (1550,'Esperance','Iradukunda','Retail','2023-04-02'), (1551,'Jean','Byiringiro','Retail','2025-12-12'), (1552,'Beatrice','Ntirenganya','SME','2025-01-18'),
    (1553,'Herve','Kayitesi','Corporate','2024-01-14'), (1554,'Claudine','Ndayisaba','SME','2024-08-16'), (1555,'Gilbert','Mutesi','Retail','2025-04-12'), (1556,'Clarisse','Hakizimana','SME','2024-11-07'),
    (1557,'Eric','Uwitonze','Retail','2023-11-29'), (1558,'Sandrine','Gasana','SME','2023-11-22'), (1559,'Bosco','Munyaneza','Retail','2024-12-16'), (1560,'Aline','Kagabo','Retail','2023-04-28'),
    (1561,'Thierry','Rwigema','Retail','2023-10-13'), (1562,'Nadine','Bizimana','Retail','2024-10-14'), (1563,'Kevine','Uwimana','SME','2024-12-21'), (1564,'Immaculee','Nsengimana','Retail','2025-09-10'),
    (1565,'Aimable','Ingabire','Retail','2026-05-28'), (1566,'Umutoni','Mugisha','Retail','2024-12-16'), (1567,'Fabrice','Niyonzima','Retail','2025-10-10'), (1568,'Liliane','Uwase','Retail','2025-08-05'),
    (1569,'Placide','Habimana','Retail','2023-11-16'), (1570,'Josiane','Mukamana','Retail','2025-06-26'), (1571,'Vincent','Tuyishime','Retail','2025-01-03'), (1572,'Ange','Nkurunziza','SME','2026-03-18'),
    (1573,'Olivier','Murenzi','Corporate','2023-01-27'), (1574,'Grace','Gatete','Retail','2024-10-02'), (1575,'Theogene','Cyusa','Retail','2025-03-30'), (1576,'Solange','Rukundo','SME','2024-05-28'),
    (1577,'Samuel','Karangwa','Retail','2024-09-20'), (1578,'Jeanne','Shema','Retail','2026-02-03'), (1579,'Patrick','Manzi','Corporate','2025-06-12'), (1580,'Peace','Iradukunda','SME','2025-02-09'),
    (1581,'Faustin','Byiringiro','Retail','2025-08-23'), (1582,'Chantal','Ntirenganya','Retail','2023-07-14'), (1583,'Cedric','Kayitesi','Retail','2026-05-30'), (1584,'Consolee','Ndayisaba','Retail','2025-05-25'),
    (1585,'Emmanuel','Mutesi','SME','2026-04-15'), (1586,'Yvonne','Hakizimana','Corporate','2025-03-09'), (1587,'Damascene','Uwitonze','Retail','2023-01-02'), (1588,'Divine','Gasana','Retail','2024-08-05'),
    (1589,'Innocent','Munyaneza','Retail','2026-05-21'), (1590,'Esperance','Kagabo','SME','2024-03-08'), (1591,'Jean','Rwigema','Retail','2023-08-01'), (1592,'Beatrice','Bizimana','Retail','2024-01-11'),
    (1593,'Herve','Uwimana','SME','2024-12-05'), (1594,'Claudine','Nsengimana','SME','2023-05-12'), (1595,'Gilbert','Ingabire','Retail','2025-12-30'), (1596,'Clarisse','Mugisha','Corporate','2025-09-24'),
    (1597,'Eric','Niyonzima','Retail','2025-04-09'), (1598,'Sandrine','Uwase','Retail','2023-06-09'), (1599,'Bosco','Habimana','Retail','2026-04-02'), (1600,'Aline','Mukamana','Retail','2023-10-15'),
    (1601,'Thierry','Tuyishime','Retail','2025-06-12'), (1602,'Nadine','Nkurunziza','Retail','2025-06-15'), (1603,'Kevine','Murenzi','Retail','2023-07-12'), (1604,'Immaculee','Gatete','Corporate','2026-05-31'),
    (1605,'Aimable','Cyusa','Retail','2023-10-23'), (1606,'Umutoni','Rukundo','Retail','2024-10-03'), (1607,'Fabrice','Karangwa','Retail','2023-10-23'), (1608,'Liliane','Shema','Retail','2025-04-28'),
    (1609,'Placide','Manzi','Retail','2025-03-16'), (1610,'Josiane','Iradukunda','Retail','2024-05-08'), (1611,'Vincent','Byiringiro','Retail','2024-09-04'), (1612,'Ange','Ntirenganya','Retail','2025-06-01'),
    (1613,'Olivier','Kayitesi','Retail','2026-05-15'), (1614,'Grace','Ndayisaba','Retail','2024-04-30'), (1615,'Theogene','Mutesi','Retail','2024-03-09'), (1616,'Solange','Hakizimana','Retail','2025-01-07'),
    (1617,'Samuel','Uwitonze','Retail','2024-09-03'), (1618,'Jeanne','Gasana','SME','2025-12-26'), (1619,'Patrick','Munyaneza','Retail','2024-06-29'), (1620,'Peace','Kagabo','Retail','2023-06-20'),
    (1621,'Faustin','Rwigema','Retail','2024-11-11'), (1622,'Chantal','Bizimana','Retail','2025-12-26'), (1623,'Cedric','Uwimana','Retail','2025-11-01'), (1624,'Consolee','Nsengimana','Retail','2024-10-17'),
    (1625,'Emmanuel','Ingabire','Retail','2025-05-15'), (1626,'Yvonne','Mugisha','Retail','2024-06-19'), (1627,'Damascene','Niyonzima','Retail','2023-06-30'), (1628,'Divine','Uwase','Retail','2026-02-09'),
    (1629,'Innocent','Habimana','Retail','2024-04-16'), (1630,'Esperance','Mukamana','Retail','2026-05-09'), (1631,'Jean','Tuyishime','Retail','2024-06-17'), (1632,'Beatrice','Nkurunziza','Retail','2024-02-10'),
    (1633,'Herve','Murenzi','Retail','2025-12-03'), (1634,'Claudine','Gatete','SME','2024-07-05'), (1635,'Gilbert','Cyusa','SME','2024-05-13'), (1636,'Clarisse','Rukundo','Retail','2025-07-29'),
    (1637,'Eric','Karangwa','Corporate','2023-07-07'), (1638,'Sandrine','Shema','SME','2024-06-14'), (1639,'Bosco','Manzi','Retail','2025-10-25'), (1640,'Aline','Iradukunda','Retail','2023-01-10'),
    (1641,'Thierry','Byiringiro','Retail','2024-07-01'), (1642,'Nadine','Ntirenganya','SME','2024-08-23'), (1643,'Kevine','Kayitesi','Corporate','2024-11-27'), (1644,'Immaculee','Ndayisaba','Retail','2026-06-12'),
    (1645,'Aimable','Mutesi','Retail','2024-01-01'), (1646,'Umutoni','Hakizimana','Retail','2023-10-08'), (1647,'Fabrice','Uwitonze','Retail','2024-09-29'), (1648,'Liliane','Gasana','Retail','2026-01-26'),
    (1649,'Placide','Munyaneza','Retail','2024-04-28'), (1650,'Josiane','Kagabo','Retail','2023-06-19'), (1651,'Vincent','Rwigema','Retail','2025-12-25'), (1652,'Ange','Bizimana','Retail','2023-08-05'),
    (1653,'Olivier','Uwimana','Retail','2023-04-17'), (1654,'Grace','Nsengimana','Retail','2024-12-30'), (1655,'Theogene','Ingabire','Retail','2024-04-06'), (1656,'Solange','Mugisha','Retail','2024-11-25'),
    (1657,'Samuel','Niyonzima','SME','2025-10-26'), (1658,'Jeanne','Uwase','Retail','2025-05-27'), (1659,'Patrick','Habimana','Retail','2026-01-28'), (1660,'Peace','Mukamana','Retail','2024-08-14'),
    (1661,'Faustin','Tuyishime','Retail','2026-04-20'), (1662,'Chantal','Nkurunziza','Corporate','2024-11-28'), (1663,'Cedric','Murenzi','Retail','2023-11-29'), (1664,'Consolee','Gatete','SME','2023-05-11'),
    (1665,'Emmanuel','Cyusa','SME','2025-05-29'), (1666,'Yvonne','Rukundo','Retail','2023-01-30'), (1667,'Damascene','Karangwa','Retail','2025-04-05'), (1668,'Divine','Shema','Retail','2024-02-21'),
    (1669,'Innocent','Manzi','Retail','2026-04-28'), (1670,'Esperance','Iradukunda','Retail','2026-01-13'), (1671,'Jean','Byiringiro','Retail','2026-02-06'), (1672,'Beatrice','Ntirenganya','Retail','2024-12-04'),
    (1673,'Herve','Kayitesi','Retail','2024-04-26'), (1674,'Claudine','Ndayisaba','SME','2025-01-04'), (1675,'Gilbert','Mutesi','Retail','2026-02-12'), (1676,'Clarisse','Hakizimana','Retail','2025-03-16'),
    (1677,'Eric','Uwitonze','Retail','2025-01-15'), (1678,'Sandrine','Gasana','Retail','2024-12-05'), (1679,'Bosco','Munyaneza','Retail','2025-03-09'), (1680,'Aline','Kagabo','Retail','2024-12-09'),
    (1681,'Thierry','Rwigema','SME','2024-11-05'), (1682,'Nadine','Bizimana','Retail','2024-03-16'), (1683,'Kevine','Uwimana','Retail','2026-02-01'), (1684,'Immaculee','Nsengimana','Retail','2026-01-01'),
    (1685,'Aimable','Ingabire','Retail','2023-08-21'), (1686,'Umutoni','Mugisha','Corporate','2025-07-25'), (1687,'Fabrice','Niyonzima','Retail','2023-03-02'), (1688,'Liliane','Uwase','Retail','2024-08-14'),
    (1689,'Placide','Habimana','Retail','2024-04-23'), (1690,'Josiane','Mukamana','Retail','2025-03-05'), (1691,'Vincent','Tuyishime','Retail','2026-05-21'), (1692,'Ange','Nkurunziza','Retail','2026-06-27'),
    (1693,'Olivier','Murenzi','Corporate','2026-06-02'), (1694,'Grace','Gatete','SME','2023-08-14'), (1695,'Theogene','Cyusa','Retail','2025-03-28'), (1696,'Solange','Rukundo','Retail','2023-08-17'),
    (1697,'Samuel','Karangwa','Retail','2023-01-09'), (1698,'Jeanne','Shema','Retail','2024-07-22'), (1699,'Patrick','Manzi','Retail','2024-01-25'), (1700,'Peace','Iradukunda','Retail','2025-09-01'),
    (1701,'Faustin','Byiringiro','Retail','2025-07-09'), (1702,'Chantal','Ntirenganya','Retail','2024-02-29'), (1703,'Cedric','Kayitesi','Retail','2025-02-20'), (1704,'Consolee','Ndayisaba','SME','2025-11-23'),
    (1705,'Emmanuel','Mutesi','Retail','2023-10-10'), (1706,'Yvonne','Hakizimana','Retail','2024-07-01'), (1707,'Damascene','Uwitonze','Retail','2024-12-01'), (1708,'Divine','Gasana','Corporate','2024-06-25'),
    (1709,'Innocent','Munyaneza','Retail','2025-08-06'), (1710,'Esperance','Kagabo','Retail','2025-03-16'), (1711,'Jean','Rwigema','Retail','2024-12-07'), (1712,'Beatrice','Bizimana','Retail','2025-09-19'),
    (1713,'Herve','Uwimana','Retail','2023-11-12'), (1714,'Claudine','Nsengimana','Corporate','2025-11-30'), (1715,'Gilbert','Ingabire','Retail','2025-04-25'), (1716,'Clarisse','Mugisha','Retail','2024-12-08'),
    (1717,'Eric','Niyonzima','Corporate','2024-03-24'), (1718,'Sandrine','Uwase','Retail','2024-05-09'), (1719,'Bosco','Habimana','Corporate','2025-09-03'), (1720,'Aline','Mukamana','Retail','2023-04-18'),
    (1721,'Thierry','Tuyishime','Retail','2024-01-20'), (1722,'Nadine','Nkurunziza','Retail','2024-04-11'), (1723,'Kevine','Murenzi','Retail','2025-08-02'), (1724,'Immaculee','Gatete','Retail','2025-03-03'),
    (1725,'Aimable','Cyusa','Retail','2025-06-20'), (1726,'Umutoni','Rukundo','Retail','2026-06-25'), (1727,'Fabrice','Karangwa','Retail','2024-05-23'), (1728,'Liliane','Shema','Retail','2025-06-05'),
    (1729,'Placide','Manzi','Retail','2025-11-08'), (1730,'Josiane','Iradukunda','SME','2024-05-05'), (1731,'Vincent','Byiringiro','Retail','2024-06-08'), (1732,'Ange','Ntirenganya','Retail','2025-11-08'),
    (1733,'Olivier','Kayitesi','SME','2023-02-22'), (1734,'Grace','Ndayisaba','Retail','2024-03-24'), (1735,'Theogene','Mutesi','Retail','2024-01-27'), (1736,'Solange','Hakizimana','Retail','2026-03-17'),
    (1737,'Samuel','Uwitonze','Retail','2023-05-25'), (1738,'Jeanne','Gasana','Corporate','2024-07-06'), (1739,'Patrick','Munyaneza','SME','2024-03-30'), (1740,'Peace','Kagabo','Corporate','2023-04-01'),
    (1741,'Faustin','Rwigema','Retail','2024-09-27'), (1742,'Chantal','Bizimana','Retail','2025-10-03'), (1743,'Cedric','Uwimana','SME','2025-01-14'), (1744,'Consolee','Nsengimana','Corporate','2025-04-13'),
    (1745,'Emmanuel','Ingabire','Retail','2026-01-21'), (1746,'Yvonne','Mugisha','Retail','2023-10-19'), (1747,'Damascene','Niyonzima','Retail','2024-01-29'), (1748,'Divine','Uwase','Retail','2025-01-10'),
    (1749,'Innocent','Habimana','Retail','2024-01-26'), (1750,'Esperance','Mukamana','Retail','2024-02-11'), (1751,'Jean','Tuyishime','Retail','2024-12-15'), (1752,'Beatrice','Nkurunziza','Retail','2023-05-09'),
    (1753,'Herve','Murenzi','Retail','2024-06-29'), (1754,'Claudine','Gatete','Retail','2026-04-02'), (1755,'Gilbert','Cyusa','Retail','2026-06-03'), (1756,'Clarisse','Rukundo','Corporate','2024-08-10'),
    (1757,'Eric','Karangwa','SME','2024-03-15'), (1758,'Sandrine','Shema','Retail','2025-11-20'), (1759,'Bosco','Manzi','SME','2023-10-28'), (1760,'Aline','Iradukunda','SME','2024-12-20'),
    (1761,'Thierry','Byiringiro','Retail','2025-07-08'), (1762,'Nadine','Ntirenganya','Retail','2026-06-25'), (1763,'Kevine','Kayitesi','SME','2025-08-23'), (1764,'Immaculee','Ndayisaba','Retail','2025-01-17'),
    (1765,'Aimable','Mutesi','Retail','2025-01-21'), (1766,'Umutoni','Hakizimana','SME','2024-09-28'), (1767,'Fabrice','Uwitonze','Retail','2026-01-14'), (1768,'Liliane','Gasana','Retail','2024-02-23'),
    (1769,'Placide','Munyaneza','SME','2024-06-14'), (1770,'Josiane','Kagabo','Corporate','2025-02-04'), (1771,'Vincent','Rwigema','SME','2023-11-23'), (1772,'Ange','Bizimana','Retail','2026-05-16'),
    (1773,'Olivier','Uwimana','Retail','2026-04-12'), (1774,'Grace','Nsengimana','Retail','2024-01-16'), (1775,'Theogene','Ingabire','Retail','2023-03-02'), (1776,'Solange','Mugisha','Retail','2026-02-09'),
    (1777,'Samuel','Niyonzima','Retail','2024-11-23'), (1778,'Jeanne','Uwase','Retail','2024-04-26'), (1779,'Patrick','Habimana','Retail','2025-01-20'), (1780,'Peace','Mukamana','Retail','2024-11-25'),
    (1781,'Faustin','Tuyishime','SME','2024-11-05'), (1782,'Chantal','Nkurunziza','Retail','2026-03-11'), (1783,'Cedric','Murenzi','SME','2024-11-06'), (1784,'Consolee','Gatete','Retail','2024-12-20'),
    (1785,'Emmanuel','Cyusa','Retail','2026-06-05'), (1786,'Yvonne','Rukundo','Retail','2025-10-26'), (1787,'Damascene','Karangwa','SME','2024-02-27'), (1788,'Divine','Shema','SME','2023-08-10'),
    (1789,'Innocent','Manzi','Retail','2023-09-28'), (1790,'Esperance','Iradukunda','Retail','2026-03-16'), (1791,'Jean','Byiringiro','Retail','2023-08-27'), (1792,'Beatrice','Ntirenganya','Retail','2024-06-25'),
    (1793,'Herve','Kayitesi','Retail','2024-09-23'), (1794,'Claudine','Ndayisaba','Retail','2023-09-28'), (1795,'Gilbert','Mutesi','Retail','2025-08-20'), (1796,'Clarisse','Hakizimana','Corporate','2026-06-01'),
    (1797,'Eric','Uwitonze','Corporate','2025-03-20'), (1798,'Sandrine','Gasana','Retail','2026-05-11'), (1799,'Bosco','Munyaneza','Retail','2023-05-16'), (1800,'Aline','Kagabo','SME','2024-12-27');

-- copy of core accounts
INSERT INTO cbs_account_reference
    (account_id, customer_id, currency, account_opening_date)
VALUES
    (500001,1001,'USD','2023-11-18'), (500002,1002,'RWF','2023-09-16'), (500003,1003,'RWF','2024-10-14'), (500004,1004,'RWF','2026-06-21'), (500005,1005,'RWF','2025-06-22'), (500006,1005,'RWF','2026-06-10'),
    (500007,1006,'RWF','2024-01-04'), (500008,1006,'RWF','2024-05-28'), (500009,1007,'RWF','2025-05-26'), (500010,1007,'RWF','2026-01-27'), (500011,1008,'USD','2025-12-05'), (500012,1009,'RWF','2023-03-18'),
    (500013,1009,'USD','2024-01-01'), (500014,1010,'USD','2026-03-20'), (500015,1011,'RWF','2025-11-04'), (500016,1011,'USD','2026-01-11'), (500017,1012,'RWF','2025-09-17'), (500018,1013,'RWF','2025-09-27'),
    (500019,1013,'RWF','2026-08-10'), (500020,1014,'USD','2023-08-27'), (500021,1015,'RWF','2025-09-28'), (500022,1016,'RWF','2023-02-28'), (500023,1017,'RWF','2026-03-20'), (500024,1017,'RWF','2026-08-10'),
    (500025,1018,'RWF','2024-02-27'), (500026,1018,'RWF','2025-07-16'), (500027,1019,'RWF','2023-10-22'), (500028,1019,'RWF','2024-12-19'), (500029,1020,'RWF','2026-03-28'), (500030,1021,'RWF','2023-08-26'),
    (500031,1021,'RWF','2025-01-20'), (500032,1022,'RWF','2024-08-31'), (500033,1022,'RWF','2025-10-19'), (500034,1023,'USD','2023-03-11'), (500035,1023,'RWF','2023-04-20'), (500036,1024,'USD','2026-01-03'),
    (500037,1025,'RWF','2024-01-08'), (500038,1026,'USD','2026-02-19'), (500039,1027,'RWF','2025-02-10'), (500040,1028,'USD','2025-01-15'), (500041,1028,'RWF','2026-05-30'), (500043,1029,'RWF','2025-03-27'),
    (500044,1029,'RWF','2026-03-04'), (500045,1030,'RWF','2024-11-30'), (500046,1031,'RWF','2026-03-14'), (500047,1032,'RWF','2024-10-05'), (500048,1033,'RWF','2024-09-19'), (500049,1034,'RWF','2023-01-11'),
    (500050,1034,'RWF','2024-02-04'), (500051,1035,'RWF','2023-01-13'), (500052,1036,'RWF','2025-09-02'), (500053,1036,'USD','2025-10-19'), (500054,1037,'USD','2023-10-17'), (500055,1037,'RWF','2024-11-08'),
    (500056,1038,'RWF','2025-08-17'), (500057,1038,'RWF','2026-07-07'), (500058,1039,'RWF','2023-07-24'), (500059,1039,'RWF','2024-06-27'), (500060,1040,'RWF','2025-09-27'), (500061,1041,'RWF','2024-12-27'),
    (500062,1041,'RWF','2026-05-10'), (500063,1042,'RWF','2025-01-30'), (500064,1043,'USD','2023-01-12'), (500065,1044,'RWF','2026-03-06'), (500066,1045,'RWF','2025-12-21'), (500067,1046,'RWF','2024-02-01'),
    (500068,1047,'USD','2025-11-30'), (500069,1048,'RWF','2025-05-17'), (500070,1048,'RWF','2026-01-14'), (500071,1049,'RWF','2025-06-23'), (500072,1050,'USD','2024-07-17'), (500073,1051,'RWF','2023-12-07'),
    (500074,1052,'RWF','2025-01-11'), (500075,1053,'USD','2023-01-05'), (500076,1054,'RWF','2025-06-07'), (500077,1054,'RWF','2025-11-17'), (500078,1054,'USD','2025-09-13'), (500079,1055,'RWF','2024-04-11'),
    (500080,1056,'RWF','2025-12-04'), (500081,1057,'RWF','2024-02-13'), (500082,1058,'RWF','2023-07-21'), (500083,1059,'RWF','2023-04-04'), (500084,1059,'RWF','2023-09-06'), (500085,1060,'RWF','2025-07-18'),
    (500086,1061,'USD','2024-07-27'), (500087,1062,'RWF','2025-10-10'), (500088,1063,'RWF','2026-01-26'), (500090,1065,'RWF','2023-10-05'), (500091,1065,'RWF','2025-01-09'), (500092,1066,'RWF','2025-01-07'),
    (500093,1067,'RWF','2025-05-20'), (500094,1068,'RWF','2023-01-12'), (500095,1068,'RWF','2024-02-09'), (500096,1069,'RWF','2026-02-25'), (500097,1070,'USD','2023-04-26'), (500098,1071,'RWF','2024-02-18'),
    (500099,1072,'RWF','2024-11-07'), (500100,1072,'RWF','2025-07-05'), (500101,1073,'RWF','2025-05-24'), (500102,1073,'RWF','2026-08-10'), (500103,1074,'RWF','2023-08-29'), (500104,1074,'RWF','2025-01-10'),
    (500105,1075,'RWF','2024-04-11'), (500106,1075,'RWF','2024-11-01'), (500107,1075,'RWF','2025-08-17'), (500108,1076,'RWF','2025-07-06'), (500109,1076,'RWF','2026-03-13'), (500110,1077,'USD','2024-03-20'),
    (500111,1078,'RWF','2023-04-22'), (500112,1078,'RWF','2023-06-08'), (500113,1079,'RWF','2023-07-31'), (500114,1080,'RWF','2024-05-26'), (500115,1080,'RWF','2024-11-03'), (500116,1081,'RWF','2026-05-11'),
    (500117,1081,'RWF','2026-06-10'), (500118,1081,'RWF','2026-08-10'), (500119,1082,'RWF','2025-08-05'), (500120,1083,'RWF','2023-03-04'), (500121,1084,'RWF','2025-10-26'), (500123,1086,'RWF','2026-06-28'),
    (500124,1086,'RWF','2026-08-10'), (500125,1087,'USD','2024-12-12'), (500126,1088,'RWF','2025-09-17'), (500127,1088,'USD','2026-08-10'), (500128,1089,'USD','2024-01-30'), (500129,1089,'RWF','2025-02-06'),
    (500130,1090,'RWF','2026-04-21'), (500131,1091,'USD','2024-10-06'), (500132,1091,'RWF','2026-01-11'), (500133,1092,'RWF','2024-04-18'), (500134,1093,'RWF','2026-04-27'), (500135,1093,'RWF','2026-06-29'),
    (500136,1094,'RWF','2025-06-10'), (500137,1094,'RWF','2025-10-26'), (500138,1094,'RWF','2025-12-22'), (500140,1095,'RWF','2023-08-30'), (500141,1096,'RWF','2026-05-26'), (500142,1096,'RWF','2026-08-10'),
    (500143,1097,'RWF','2026-03-10'), (500144,1097,'RWF','2026-08-10'), (500145,1098,'RWF','2023-11-03'), (500146,1098,'RWF','2024-10-30'), (500147,1098,'RWF','2025-03-24'), (500148,1099,'RWF','2023-09-26'),
    (500149,1099,'RWF','2024-10-08'), (500150,1100,'RWF','2025-08-14'), (500151,1100,'RWF','2025-10-24'), (500152,1101,'RWF','2026-06-27'), (500153,1102,'RWF','2025-11-12'), (500154,1102,'USD','2026-08-10'),
    (500155,1103,'RWF','2024-04-12'), (500156,1103,'RWF','2025-01-18'), (500157,1104,'USD','2025-05-07'), (500158,1105,'RWF','2024-12-03'), (500159,1106,'RWF','2024-11-20'), (500160,1107,'RWF','2025-08-09'),
    (500161,1108,'RWF','2025-07-13'), (500162,1108,'RWF','2026-05-17'), (500163,1108,'RWF','2025-09-08'), (500164,1109,'RWF','2024-03-22'), (500165,1109,'RWF','2025-07-22'), (500166,1110,'RWF','2026-05-26'),
    (500167,1110,'RWF','2026-08-10'), (500168,1111,'RWF','2024-01-15'), (500169,1112,'USD','2024-07-22'), (500170,1112,'RWF','2025-06-29'), (500171,1113,'RWF','2025-09-27'), (500172,1114,'RWF','2024-09-29'),
    (500173,1115,'RWF','2024-04-07'), (500174,1116,'RWF','2025-07-26'), (500175,1116,'RWF','2026-07-18'), (500176,1117,'RWF','2023-04-12'), (500177,1117,'RWF','2024-04-20'), (500178,1118,'RWF','2026-02-09'),
    (500179,1119,'RWF','2024-08-31'), (500180,1119,'RWF','2025-11-20'), (500181,1120,'RWF','2023-08-18'), (500182,1121,'USD','2026-04-12'), (500183,1122,'RWF','2023-11-03'), (500184,1122,'RWF','2024-05-19'),
    (500185,1123,'RWF','2024-11-08'), (500186,1124,'RWF','2024-11-14'), (500187,1124,'USD','2026-01-02'), (500188,1125,'RWF','2026-02-19'), (500189,1125,'RWF','2026-08-10'), (500190,1126,'RWF','2024-07-03'),
    (500191,1126,'RWF','2025-04-05'), (500192,1127,'RWF','2025-11-19'), (500193,1127,'RWF','2026-08-10'), (500194,1128,'RWF','2024-03-13'), (500195,1129,'RWF','2025-10-14'), (500196,1129,'RWF','2026-08-10'),
    (500197,1130,'RWF','2025-03-13'), (500198,1131,'RWF','2023-02-18'), (500199,1132,'RWF','2025-03-01'), (500200,1133,'RWF','2024-06-12'), (500201,1133,'RWF','2025-08-27'), (500202,1134,'RWF','2024-07-13'),
    (500203,1135,'USD','2025-10-23'), (500204,1135,'RWF','2026-08-10'), (500205,1136,'RWF','2024-07-27'), (500206,1137,'RWF','2023-11-21'), (500207,1137,'RWF','2025-04-15'), (500208,1138,'RWF','2023-10-02'),
    (500209,1138,'USD','2024-04-13'), (500210,1139,'USD','2026-01-12'), (500211,1139,'RWF','2026-08-10'), (500212,1140,'RWF','2023-05-24'), (500213,1140,'RWF','2023-12-11'), (500214,1140,'RWF','2023-12-22'),
    (500215,1141,'RWF','2025-09-02'), (500216,1141,'RWF','2026-08-10'), (500217,1142,'RWF','2025-12-30'), (500218,1143,'RWF','2023-07-17'), (500219,1144,'RWF','2024-05-31'), (500220,1144,'RWF','2025-04-01'),
    (500221,1144,'RWF','2025-03-08'), (500222,1145,'RWF','2024-11-09'), (500223,1145,'RWF','2025-01-23'), (500224,1146,'RWF','2025-05-17'), (500225,1146,'RWF','2026-05-04'), (500226,1146,'RWF','2025-06-21'),
    (500227,1147,'RWF','2025-12-26'), (500228,1148,'RWF','2024-07-26'), (500229,1148,'RWF','2025-10-21'), (500230,1149,'RWF','2024-04-22'), (500231,1150,'RWF','2024-05-20'), (500232,1150,'RWF','2025-04-28'),
    (500233,1151,'RWF','2025-07-21'), (500234,1152,'RWF','2024-10-02'), (500235,1153,'RWF','2025-03-04'), (500236,1153,'RWF','2026-06-01'), (500237,1154,'RWF','2025-02-17'), (500238,1155,'RWF','2025-12-18'),
    (500239,1156,'RWF','2025-09-30'), (500240,1156,'RWF','2026-01-20'), (500241,1157,'RWF','2023-02-19'), (500242,1157,'RWF','2023-10-27'), (500243,1158,'RWF','2025-08-27'), (500244,1158,'RWF','2026-08-10'),
    (500245,1159,'RWF','2024-12-07'), (500246,1159,'RWF','2026-01-20'), (500247,1160,'RWF','2024-06-09'), (500248,1160,'RWF','2025-10-12'), (500249,1161,'RWF','2023-05-05'), (500250,1161,'RWF','2024-09-18'),
    (500251,1162,'RWF','2024-06-01'), (500252,1163,'RWF','2026-05-05'), (500253,1164,'RWF','2023-04-29'), (500254,1165,'RWF','2024-02-20'), (500255,1166,'RWF','2025-04-07'), (500256,1166,'RWF','2025-12-01'),
    (500257,1167,'RWF','2026-04-19'), (500259,1168,'RWF','2023-08-30'), (500260,1169,'RWF','2024-09-06'), (500261,1169,'RWF','2025-03-19'), (500262,1170,'RWF','2025-02-04'), (500263,1170,'RWF','2025-08-19'),
    (500264,1171,'USD','2023-11-09'), (500265,1172,'RWF','2023-03-16'), (500266,1172,'RWF','2023-10-05'), (500267,1172,'RWF','2024-04-21'), (500268,1173,'USD','2026-02-18'), (500269,1173,'RWF','2026-05-16'),
    (500271,1174,'RWF','2026-08-10'), (500272,1175,'RWF','2023-07-04'), (500273,1175,'RWF','2024-02-04'), (500274,1176,'USD','2023-10-29'), (500275,1177,'RWF','2025-11-21'), (500276,1177,'RWF','2026-08-10'),
    (500277,1178,'RWF','2026-04-03'), (500278,1178,'RWF','2026-07-03'), (500279,1179,'RWF','2023-12-28'), (500280,1179,'RWF','2025-03-23'), (500282,1181,'RWF','2026-02-05'), (500283,1182,'USD','2024-04-28'),
    (500284,1182,'RWF','2025-05-11'), (500285,1183,'RWF','2024-10-04'), (500286,1184,'RWF','2026-03-20'), (500287,1184,'RWF','2026-08-10'), (500289,1186,'USD','2025-03-19'), (500290,1187,'RWF','2026-04-15'),
    (500291,1187,'RWF','2026-06-23'), (500292,1188,'USD','2024-05-23'), (500293,1188,'USD','2024-10-15'), (500294,1189,'RWF','2023-03-21'), (500295,1189,'RWF','2024-03-29'), (500296,1190,'RWF','2026-05-15'),
    (500297,1190,'RWF','2026-08-10'), (500298,1191,'RWF','2024-10-30'), (500299,1191,'RWF','2025-03-23'), (500300,1192,'USD','2024-09-09'), (500301,1193,'RWF','2024-06-21'), (500302,1194,'RWF','2024-09-09'),
    (500303,1194,'RWF','2025-12-25'), (500304,1195,'RWF','2025-03-14'), (500305,1195,'USD','2026-02-10'), (500306,1196,'RWF','2026-01-04'), (500307,1197,'RWF','2023-07-19'), (500308,1198,'RWF','2025-03-15'),
    (500309,1198,'RWF','2026-01-02'), (500310,1199,'RWF','2023-04-05'), (500311,1200,'RWF','2023-08-29'), (500312,1200,'RWF','2024-12-18'), (500313,1201,'RWF','2024-05-18'), (500314,1202,'RWF','2025-08-19'),
    (500315,1202,'USD','2026-01-21'), (500316,1203,'RWF','2024-02-28'), (500317,1203,'RWF','2024-12-19'), (500318,1204,'RWF','2026-06-01'), (500319,1204,'RWF','2026-08-10'), (500320,1205,'USD','2025-10-06'),
    (500321,1205,'RWF','2026-07-08'), (500322,1206,'RWF','2023-09-25'), (500323,1207,'RWF','2026-02-21'), (500324,1208,'RWF','2023-05-04'), (500325,1208,'RWF','2023-06-27'), (500326,1209,'RWF','2026-02-15'),
    (500327,1209,'RWF','2026-08-10'), (500328,1210,'RWF','2025-04-06'), (500329,1211,'RWF','2023-12-19'), (500330,1211,'RWF','2025-04-03'), (500331,1212,'RWF','2025-04-24'), (500332,1212,'RWF','2025-11-25'),
    (500333,1213,'RWF','2023-01-25'), (500334,1213,'RWF','2023-07-25'), (500335,1214,'RWF','2023-12-02'), (500336,1215,'USD','2023-03-23'), (500337,1216,'RWF','2025-09-16'), (500338,1216,'RWF','2026-08-10'),
    (500339,1216,'RWF','2026-08-10'), (500340,1217,'RWF','2024-07-09'), (500341,1217,'RWF','2025-11-17'), (500342,1217,'USD','2025-08-07'), (500343,1218,'RWF','2026-05-22'), (500344,1219,'RWF','2024-06-14'),
    (500345,1219,'RWF','2024-09-08'), (500346,1220,'USD','2024-03-26'), (500347,1221,'USD','2025-09-24'), (500348,1221,'RWF','2026-08-10'), (500349,1222,'RWF','2025-04-27'), (500352,1224,'RWF','2024-01-27'),
    (500353,1225,'RWF','2023-11-10'), (500354,1226,'USD','2025-06-04'), (500355,1226,'RWF','2025-08-28'), (500356,1227,'RWF','2024-06-08'), (500357,1227,'RWF','2025-03-23'), (500358,1227,'RWF','2025-08-19'),
    (500359,1228,'USD','2025-06-25'), (500360,1229,'RWF','2023-01-01'), (500361,1229,'RWF','2023-06-18'), (500362,1230,'USD','2024-11-15'), (500363,1231,'RWF','2023-07-31'), (500364,1231,'RWF','2024-06-19'),
    (500366,1233,'RWF','2023-10-07'), (500367,1234,'RWF','2025-05-17'), (500368,1234,'RWF','2026-02-27'), (500369,1235,'USD','2026-05-23'), (500370,1235,'RWF','2026-08-10'), (500371,1235,'RWF','2026-07-03'),
    (500372,1236,'USD','2023-09-06'), (500373,1237,'RWF','2023-03-26'), (500374,1237,'RWF','2023-12-10'), (500375,1238,'RWF','2023-04-10'), (500376,1238,'RWF','2024-08-23'), (500377,1239,'RWF','2024-10-14'),
    (500378,1239,'RWF','2025-08-19'), (500379,1240,'RWF','2025-07-04'), (500380,1240,'RWF','2026-08-10'), (500381,1241,'USD','2023-07-06'), (500382,1241,'RWF','2024-07-10'), (500384,1243,'USD','2024-11-05'),
    (500385,1243,'USD','2025-12-21'), (500386,1244,'RWF','2025-07-07'), (500387,1244,'RWF','2025-11-13'), (500388,1245,'RWF','2023-08-29'), (500389,1245,'RWF','2024-08-23'), (500390,1246,'RWF','2023-11-17'),
    (500391,1246,'RWF','2024-10-15'), (500392,1246,'RWF','2024-05-08'), (500393,1247,'RWF','2024-11-18'), (500394,1248,'RWF','2025-12-10'), (500395,1248,'RWF','2026-08-10'), (500396,1249,'RWF','2024-06-16'),
    (500397,1250,'RWF','2025-02-03'), (500398,1251,'RWF','2025-06-26'), (500399,1252,'RWF','2023-09-10'), (500400,1253,'RWF','2024-01-25'), (500401,1253,'RWF','2024-06-23'), (500402,1254,'USD','2025-02-04'),
    (500403,1255,'RWF','2023-11-30'), (500404,1255,'RWF','2024-11-12'), (500405,1256,'RWF','2023-02-20'), (500406,1257,'RWF','2024-04-04'), (500407,1257,'RWF','2024-09-03'), (500408,1258,'RWF','2025-04-13'),
    (500409,1259,'RWF','2023-01-30'), (500410,1259,'RWF','2023-12-31'), (500411,1260,'RWF','2023-06-17'), (500412,1261,'RWF','2023-11-01'), (500413,1262,'RWF','2026-03-02'), (500414,1262,'RWF','2026-06-15'),
    (500415,1263,'USD','2023-08-24'), (500416,1263,'RWF','2024-03-23'), (500417,1264,'RWF','2024-11-13'), (500418,1264,'RWF','2025-11-25'), (500419,1265,'USD','2024-04-02'), (500420,1266,'RWF','2023-02-01'),
    (500421,1267,'RWF','2024-06-02'), (500422,1268,'RWF','2023-04-09'), (500423,1269,'RWF','2025-04-09'), (500424,1269,'RWF','2026-03-23'), (500425,1270,'RWF','2024-03-16'), (500426,1271,'RWF','2024-01-17'),
    (500427,1272,'RWF','2026-03-04'), (500428,1272,'RWF','2026-08-10'), (500429,1273,'RWF','2025-03-31'), (500430,1273,'RWF','2025-06-23'), (500431,1274,'USD','2025-07-06'), (500432,1274,'RWF','2026-03-02'),
    (500433,1275,'RWF','2023-04-27'), (500434,1275,'RWF','2023-06-21'), (500435,1276,'RWF','2025-08-16'), (500436,1276,'RWF','2026-04-24'), (500437,1277,'RWF','2026-05-23'), (500438,1278,'RWF','2026-03-06'),
    (500439,1278,'USD','2026-08-10'), (500440,1279,'RWF','2025-01-12'), (500441,1279,'RWF','2026-01-17'), (500442,1280,'RWF','2023-12-09'), (500443,1280,'RWF','2024-06-25'), (500445,1281,'RWF','2025-05-26'),
    (500446,1282,'USD','2025-03-25'), (500447,1283,'RWF','2023-05-29'), (500448,1283,'RWF','2024-02-20'), (500449,1284,'RWF','2023-02-08'), (500450,1284,'RWF','2023-09-02'), (500451,1285,'RWF','2023-11-05'),
    (500452,1285,'RWF','2025-02-15'), (500453,1286,'RWF','2025-06-30'), (500454,1286,'RWF','2025-10-22'), (500455,1287,'RWF','2026-05-25'), (500456,1287,'RWF','2026-08-10'), (500457,1288,'RWF','2024-07-31'),
    (500458,1289,'RWF','2023-07-03'), (500460,1290,'RWF','2024-09-03'), (500461,1290,'RWF','2025-02-03'), (500462,1291,'RWF','2024-01-30'), (500463,1291,'RWF','2025-02-02'), (500464,1292,'RWF','2026-01-28'),
    (500465,1293,'RWF','2025-01-02'), (500466,1293,'RWF','2026-01-02'), (500467,1294,'RWF','2023-08-24'), (500468,1294,'RWF','2023-11-19'), (500469,1295,'USD','2023-11-27'), (500470,1295,'RWF','2025-01-18'),
    (500471,1296,'RWF','2025-01-06'), (500472,1296,'RWF','2025-02-12'), (500473,1297,'RWF','2025-05-02'), (500474,1298,'RWF','2023-06-30'), (500475,1299,'RWF','2024-10-28'), (500476,1299,'RWF','2026-04-10'),
    (500477,1300,'RWF','2023-04-19'), (500478,1300,'USD','2024-08-09'), (500479,1301,'RWF','2026-06-14'), (500480,1302,'RWF','2023-04-04'), (500481,1302,'RWF','2024-04-20'), (500482,1303,'RWF','2025-09-13'),
    (500483,1303,'RWF','2026-07-08'), (500484,1304,'RWF','2026-02-12'), (500485,1305,'USD','2024-09-12'), (500486,1306,'RWF','2026-06-26'), (500487,1306,'RWF','2026-08-10'), (500488,1307,'RWF','2023-05-12'),
    (500489,1308,'RWF','2024-07-09'), (500490,1308,'RWF','2025-08-13'), (500491,1308,'RWF','2024-11-27'), (500492,1309,'RWF','2026-02-21'), (500493,1310,'RWF','2025-09-13'), (500494,1310,'RWF','2026-05-22'),
    (500495,1311,'RWF','2025-03-12'), (500496,1311,'RWF','2026-02-08'), (500497,1312,'RWF','2023-09-14'), (500498,1312,'RWF','2024-11-07'), (500499,1313,'RWF','2026-05-13'), (500500,1314,'RWF','2024-12-25'),
    (500501,1315,'RWF','2025-02-26'), (500502,1315,'RWF','2026-06-26'), (500503,1316,'RWF','2024-01-27'), (500504,1316,'USD','2025-06-03'), (500505,1316,'RWF','2024-07-02'), (500506,1317,'RWF','2023-05-27'),
    (500507,1317,'RWF','2024-03-30'), (500508,1317,'USD','2023-12-05'), (500509,1318,'RWF','2025-08-28'), (500510,1319,'RWF','2025-03-23'), (500511,1320,'RWF','2025-11-28'), (500512,1321,'RWF','2024-01-27'),
    (500513,1322,'RWF','2023-12-14'), (500514,1323,'RWF','2024-03-27'), (500515,1323,'USD','2024-09-16'), (500516,1324,'RWF','2023-09-07'), (500517,1325,'RWF','2023-05-07'), (500518,1326,'RWF','2025-05-22'),
    (500519,1326,'RWF','2026-07-24'), (500520,1327,'RWF','2024-01-14'), (500521,1327,'RWF','2025-02-16'), (500522,1327,'RWF','2025-02-19'), (500523,1328,'USD','2024-08-14'), (500524,1328,'RWF','2025-11-03'),
    (500525,1329,'RWF','2024-04-07'), (500526,1329,'USD','2025-04-11'), (500527,1330,'RWF','2025-05-30'), (500528,1331,'RWF','2023-05-22'), (500529,1331,'RWF','2024-03-31'), (500530,1332,'RWF','2024-03-12'),
    (500531,1332,'RWF','2025-06-30'), (500532,1332,'RWF','2025-04-03'), (500533,1333,'RWF','2026-01-10'), (500534,1333,'RWF','2026-03-19'), (500535,1333,'RWF','2026-08-10'), (500536,1334,'RWF','2023-01-27'),
    (500537,1335,'RWF','2024-01-01'), (500538,1336,'RWF','2025-03-26'), (500539,1337,'USD','2025-03-07'), (500540,1338,'RWF','2024-03-22'), (500541,1339,'USD','2025-11-20'), (500542,1340,'USD','2024-10-10'),
    (500543,1340,'RWF','2025-06-12'), (500544,1341,'USD','2024-12-01'), (500545,1341,'RWF','2025-07-25'), (500546,1341,'RWF','2025-10-03'), (500547,1342,'RWF','2026-04-09'), (500548,1343,'RWF','2023-11-06'),
    (500549,1343,'RWF','2024-09-25'), (500550,1344,'USD','2025-02-04'), (500551,1345,'RWF','2024-06-05'), (500552,1346,'RWF','2024-10-09'), (500553,1346,'RWF','2025-01-27'), (500554,1347,'RWF','2023-11-03'),
    (500555,1347,'RWF','2024-12-18'), (500556,1347,'RWF','2024-01-26'), (500557,1348,'RWF','2023-11-25'), (500558,1349,'RWF','2024-02-14'), (500559,1350,'RWF','2025-09-15'), (500560,1350,'RWF','2026-07-31'),
    (500561,1351,'RWF','2025-06-19'), (500562,1351,'RWF','2026-08-10'), (500563,1352,'RWF','2024-10-15'), (500564,1352,'RWF','2025-10-26'), (500565,1353,'RWF','2024-04-25'), (500566,1354,'RWF','2023-01-28'),
    (500567,1354,'USD','2024-01-24'), (500568,1355,'RWF','2023-04-11'), (500569,1356,'USD','2026-05-30'), (500570,1357,'USD','2025-04-16'), (500571,1357,'RWF','2025-05-25'), (500572,1358,'USD','2024-08-11'),
    (500573,1358,'USD','2025-07-04'), (500574,1359,'RWF','2025-12-27'), (500575,1360,'RWF','2025-06-05'), (500576,1360,'RWF','2026-03-03'), (500577,1361,'RWF','2024-06-27'), (500578,1361,'RWF','2025-08-01'),
    (500579,1362,'RWF','2024-07-01'), (500580,1362,'RWF','2025-01-14'), (500581,1363,'RWF','2024-11-30'), (500582,1364,'RWF','2023-12-08'), (500583,1365,'RWF','2023-05-29'), (500584,1365,'USD','2023-07-04'),
    (500585,1365,'RWF','2024-04-24'), (500586,1366,'USD','2023-09-22'), (500587,1367,'RWF','2024-02-10'), (500588,1368,'RWF','2026-04-30'), (500589,1369,'RWF','2025-07-19'), (500590,1370,'RWF','2023-02-18'),
    (500591,1371,'RWF','2023-06-22'), (500592,1371,'RWF','2024-03-16'), (500593,1372,'RWF','2024-07-08'), (500594,1372,'RWF','2025-05-20'), (500595,1373,'RWF','2025-06-17'), (500596,1373,'RWF','2026-08-10'),
    (500597,1373,'RWF','2026-07-25'), (500598,1374,'RWF','2023-12-25'), (500599,1375,'RWF','2024-11-22'), (500600,1375,'RWF','2025-04-25'), (500602,1376,'RWF','2025-09-27'), (500603,1377,'RWF','2025-01-19'),
    (500604,1377,'RWF','2025-06-20'), (500605,1378,'RWF','2025-09-03'), (500606,1378,'RWF','2026-08-10'), (500607,1379,'RWF','2025-02-13'), (500608,1380,'RWF','2024-01-26'), (500609,1380,'RWF','2024-09-21'),
    (500610,1381,'RWF','2024-05-24'), (500611,1382,'RWF','2024-01-12'), (500612,1382,'RWF','2024-11-11'), (500613,1383,'RWF','2024-09-16'), (500614,1383,'RWF','2024-12-05'), (500615,1383,'RWF','2025-06-27'),
    (500616,1384,'RWF','2026-06-04'), (500617,1384,'RWF','2026-08-10'), (500618,1385,'RWF','2024-10-14'), (500619,1385,'RWF','2025-05-12'), (500620,1386,'RWF','2024-12-25'), (500621,1386,'RWF','2026-04-18'),
    (500622,1387,'USD','2026-02-01'), (500623,1388,'RWF','2025-01-18'), (500624,1388,'RWF','2025-08-18'), (500625,1389,'USD','2025-04-06'), (500626,1389,'RWF','2025-05-08'), (500627,1390,'RWF','2023-01-04'),
    (500628,1391,'RWF','2026-02-11'), (500629,1391,'RWF','2026-08-10'), (500630,1392,'USD','2024-07-23'), (500631,1393,'RWF','2023-07-15'), (500632,1393,'RWF','2024-03-09'), (500633,1394,'RWF','2024-11-26'),
    (500634,1394,'RWF','2025-03-28'), (500635,1394,'RWF','2025-04-14'), (500636,1395,'USD','2024-05-16'), (500637,1396,'USD','2026-03-04'), (500638,1397,'RWF','2026-05-24'), (500639,1398,'RWF','2024-01-07'),
    (500640,1399,'USD','2023-01-20'), (500641,1400,'RWF','2025-10-20'), (500642,1400,'RWF','2026-08-10'), (500643,1401,'RWF','2026-06-16'), (500644,1402,'RWF','2023-12-27'), (500645,1403,'RWF','2025-08-25'),
    (500646,1403,'RWF','2026-04-14'), (500647,1404,'RWF','2023-10-12'), (500648,1404,'USD','2024-12-29'), (500649,1405,'USD','2023-02-11'), (500650,1406,'USD','2025-04-03'), (500651,1406,'USD','2026-01-19'),
    (500652,1407,'RWF','2025-06-09'), (500653,1408,'USD','2025-10-12'), (500654,1409,'RWF','2024-02-28'), (500655,1409,'RWF','2024-06-22'), (500656,1409,'RWF','2024-11-20'), (500657,1410,'USD','2023-05-01'),
    (500658,1410,'RWF','2024-08-28'), (500659,1411,'RWF','2024-02-12'), (500661,1412,'RWF','2025-05-23'), (500662,1413,'USD','2024-05-21'), (500663,1414,'RWF','2023-07-18'), (500664,1415,'RWF','2024-08-16'),
    (500665,1416,'RWF','2025-12-23'), (500666,1417,'RWF','2025-06-25'), (500667,1417,'RWF','2026-08-10'), (500668,1418,'RWF','2025-04-24'), (500669,1419,'RWF','2026-02-25'), (500670,1419,'RWF','2026-08-05'),
    (500671,1420,'RWF','2024-01-07'), (500672,1420,'RWF','2024-04-02'), (500673,1420,'USD','2025-05-06'), (500674,1421,'RWF','2023-09-24'), (500675,1421,'RWF','2024-12-26'), (500676,1421,'RWF','2024-09-27'),
    (500677,1422,'RWF','2025-11-11'), (500678,1422,'RWF','2026-07-09'), (500679,1423,'RWF','2024-05-01'), (500680,1424,'RWF','2025-11-25'), (500681,1425,'RWF','2024-11-14'), (500682,1426,'RWF','2026-05-05'),
    (500683,1427,'RWF','2023-06-03'), (500684,1428,'RWF','2024-07-06'), (500685,1428,'USD','2025-04-01'), (500686,1428,'RWF','2025-05-02'), (500687,1429,'RWF','2025-04-27'), (500688,1429,'RWF','2025-08-08'),
    (500689,1430,'RWF','2024-12-20'), (500690,1430,'RWF','2026-02-22'), (500691,1430,'RWF','2026-01-30'), (500692,1431,'RWF','2025-06-21'), (500693,1432,'RWF','2025-09-22'), (500694,1432,'RWF','2025-10-28'),
    (500695,1433,'RWF','2024-07-08'), (500696,1433,'RWF','2025-10-15'), (500697,1433,'USD','2025-09-27'), (500698,1434,'RWF','2026-05-16'), (500699,1434,'RWF','2026-08-10'), (500700,1435,'RWF','2024-06-10'),
    (500701,1435,'RWF','2024-09-15'), (500702,1436,'RWF','2025-02-12'), (500703,1437,'RWF','2025-05-20'), (500704,1437,'RWF','2025-11-13'), (500705,1438,'RWF','2025-11-29'), (500706,1438,'RWF','2026-08-10'),
    (500707,1439,'RWF','2025-10-26'), (500708,1440,'RWF','2023-06-19'), (500709,1440,'RWF','2024-04-13'), (500710,1440,'RWF','2024-05-16'), (500711,1441,'USD','2023-05-25'), (500712,1442,'RWF','2026-03-02'),
    (500713,1442,'RWF','2026-08-10'), (500714,1442,'RWF','2026-08-10'), (500715,1443,'USD','2023-10-22'), (500717,1445,'RWF','2024-07-28'), (500720,1446,'RWF','2024-10-29'), (500721,1446,'RWF','2025-01-21'),
    (500722,1447,'RWF','2024-04-20'), (500723,1448,'RWF','2024-05-28'), (500724,1449,'USD','2025-09-04'), (500725,1450,'RWF','2023-09-01'), (500726,1450,'RWF','2024-06-02'), (500727,1451,'RWF','2023-08-29'),
    (500728,1452,'RWF','2023-03-22'), (500729,1453,'RWF','2025-08-13'), (500730,1454,'RWF','2023-06-05'), (500731,1455,'RWF','2023-12-23'), (500732,1456,'RWF','2023-11-21'), (500733,1457,'USD','2023-01-16'),
    (500734,1458,'RWF','2023-05-23'), (500735,1458,'RWF','2024-02-03'), (500736,1459,'RWF','2023-03-02'), (500737,1460,'RWF','2024-05-20'), (500738,1461,'RWF','2025-02-16'), (500739,1462,'RWF','2024-06-26'),
    (500740,1462,'RWF','2025-04-09'), (500741,1463,'RWF','2023-06-18'), (500742,1463,'RWF','2024-08-05'), (500743,1464,'RWF','2026-05-22'), (500744,1464,'USD','2026-08-10'), (500745,1465,'RWF','2025-02-21'),
    (500746,1466,'RWF','2024-02-16'), (500747,1466,'RWF','2024-08-15'), (500748,1467,'RWF','2025-03-08'), (500749,1467,'RWF','2026-01-24'), (500750,1467,'RWF','2026-03-02'), (500751,1468,'RWF','2024-12-01'),
    (500752,1468,'RWF','2025-01-20'), (500754,1469,'RWF','2024-02-16'), (500755,1470,'RWF','2023-12-18'), (500756,1470,'RWF','2024-09-12'), (500757,1471,'USD','2023-08-10'), (500758,1471,'USD','2024-05-06'),
    (500759,1472,'RWF','2023-11-20'), (500760,1472,'RWF','2024-01-05'), (500761,1473,'RWF','2025-02-23'), (500762,1473,'RWF','2025-09-05'), (500763,1474,'RWF','2025-10-06'), (500764,1475,'RWF','2023-05-08'),
    (500765,1475,'RWF','2024-05-12'), (500766,1476,'RWF','2024-03-23'), (500767,1476,'RWF','2024-11-27'), (500768,1477,'RWF','2025-07-15'), (500769,1477,'RWF','2025-08-19'), (500770,1477,'RWF','2026-05-10'),
    (500771,1478,'RWF','2024-11-27'), (500772,1479,'RWF','2025-11-26'), (500773,1479,'RWF','2026-03-28'), (500774,1480,'USD','2024-06-11'), (500775,1481,'RWF','2025-08-28'), (500776,1482,'USD','2025-12-25'),
    (500778,1484,'RWF','2023-07-31'), (500779,1485,'RWF','2023-05-29'), (500781,1485,'RWF','2024-03-18'), (500782,1486,'RWF','2026-05-05'), (500783,1486,'RWF','2026-08-10'), (500784,1487,'RWF','2026-01-29'),
    (500785,1487,'RWF','2026-08-10'), (500786,1488,'RWF','2023-05-19'), (500787,1489,'RWF','2025-01-06'), (500788,1489,'RWF','2025-04-12'), (500789,1490,'RWF','2025-09-04'), (500790,1490,'RWF','2026-03-19'),
    (500791,1491,'USD','2025-02-11'), (500792,1492,'USD','2023-08-08'), (500793,1492,'USD','2024-08-11'), (500794,1493,'RWF','2024-11-25'), (500795,1494,'RWF','2023-09-14'), (500796,1494,'USD','2024-01-22'),
    (500797,1495,'RWF','2026-01-17'), (500798,1496,'RWF','2026-04-24'), (500799,1496,'RWF','2026-08-10'), (500800,1497,'USD','2025-03-30'), (500801,1498,'RWF','2025-07-14'), (500802,1498,'RWF','2025-08-15'),
    (500803,1499,'RWF','2026-06-14'), (500804,1499,'RWF','2026-08-10'), (500805,1500,'RWF','2023-07-14'), (500806,1501,'RWF','2025-12-18'), (500807,1502,'RWF','2025-08-23'), (500808,1502,'RWF','2026-08-10'),
    (500810,1503,'RWF','2025-05-09'), (500811,1504,'USD','2024-06-09'), (500812,1505,'RWF','2025-09-13'), (500813,1505,'RWF','2025-11-24'), (500814,1505,'RWF','2026-08-10'), (500815,1506,'RWF','2024-09-04'),
    (500816,1507,'USD','2023-03-02'), (500817,1508,'RWF','2024-06-18'), (500818,1508,'USD','2025-06-14'), (500819,1509,'RWF','2026-03-20'), (500820,1510,'RWF','2025-06-01'), (500821,1510,'USD','2025-11-07'),
    (500822,1511,'USD','2025-10-02'), (500823,1511,'RWF','2026-08-10'), (500824,1512,'RWF','2024-10-21'), (500825,1513,'RWF','2025-08-12'), (500826,1513,'RWF','2026-03-16'), (500827,1514,'USD','2024-10-11'),
    (500829,1516,'RWF','2023-12-20'), (500830,1516,'RWF','2025-03-07'), (500831,1517,'RWF','2026-02-13'), (500832,1518,'USD','2024-09-07'), (500833,1519,'RWF','2025-07-25'), (500834,1520,'RWF','2023-02-02'),
    (500835,1520,'RWF','2023-12-04'), (500836,1521,'RWF','2023-09-07'), (500838,1522,'RWF','2024-04-07'), (500839,1523,'RWF','2024-03-25'), (500840,1524,'RWF','2024-01-09'), (500841,1525,'RWF','2025-10-06'),
    (500842,1525,'USD','2026-07-18'), (500843,1526,'RWF','2026-05-16'), (500844,1527,'RWF','2023-11-12'), (500845,1527,'RWF','2024-07-23'), (500846,1528,'USD','2025-07-23'), (500847,1529,'RWF','2026-04-28'),
    (500848,1530,'RWF','2025-06-10'), (500849,1530,'RWF','2026-01-04'), (500850,1531,'RWF','2024-02-12'), (500851,1531,'RWF','2025-05-18'), (500852,1531,'RWF','2024-07-25'), (500853,1532,'RWF','2024-02-13'),
    (500854,1533,'USD','2024-05-13'), (500855,1534,'RWF','2026-03-25'), (500856,1534,'RWF','2026-08-10'), (500857,1535,'USD','2024-12-08'), (500858,1536,'RWF','2024-04-29'), (500859,1537,'RWF','2023-09-25'),
    (500860,1538,'RWF','2023-04-09'), (500861,1539,'USD','2025-05-05'), (500862,1540,'RWF','2025-03-25'), (500863,1540,'RWF','2026-01-16'), (500864,1541,'RWF','2025-07-26'), (500867,1543,'RWF','2025-06-13'),
    (500868,1543,'RWF','2024-07-11'), (500870,1544,'RWF','2025-10-10'), (500871,1545,'RWF','2024-10-15'), (500872,1545,'RWF','2025-10-06'), (500873,1546,'RWF','2023-11-05'), (500874,1546,'RWF','2024-09-09'),
    (500875,1547,'RWF','2023-01-06'), (500876,1547,'RWF','2023-06-07'), (500877,1548,'RWF','2025-05-07'), (500878,1549,'RWF','2024-11-11'), (500879,1550,'RWF','2023-04-02'), (500880,1551,'USD','2025-12-12'),
    (500881,1552,'RWF','2025-01-18'), (500882,1552,'RWF','2025-04-19'), (500883,1553,'RWF','2024-01-14'), (500884,1553,'RWF','2025-06-10'), (500885,1553,'RWF','2024-04-04'), (500886,1554,'RWF','2024-08-16'),
    (500887,1554,'RWF','2024-11-13'), (500888,1555,'USD','2025-04-12'), (500889,1555,'RWF','2026-01-17'), (500890,1556,'RWF','2024-11-07'), (500891,1556,'RWF','2025-01-11'), (500893,1558,'RWF','2023-11-22'),
    (500894,1558,'RWF','2024-07-30'), (500895,1559,'RWF','2024-12-16'), (500896,1560,'RWF','2023-04-28'), (500897,1561,'RWF','2023-10-13'), (500898,1562,'RWF','2024-10-14'), (500899,1563,'USD','2024-12-21'),
    (500900,1563,'RWF','2026-04-22'), (500901,1564,'USD','2025-09-10'), (500902,1565,'RWF','2026-05-28'), (500903,1565,'RWF','2026-08-10'), (500904,1566,'USD','2024-12-16'), (500905,1567,'RWF','2025-10-10'),
    (500906,1568,'RWF','2025-08-05'), (500907,1569,'RWF','2023-11-16'), (500908,1569,'USD','2025-02-06'), (500910,1571,'RWF','2025-01-03'), (500911,1572,'RWF','2026-03-18'), (500912,1572,'RWF','2026-08-10'),
    (500913,1573,'RWF','2023-01-27'), (500914,1573,'RWF','2023-08-15'), (500915,1573,'USD','2023-03-05'), (500916,1574,'RWF','2024-10-02'), (500917,1574,'RWF','2025-09-08'), (500918,1575,'RWF','2025-03-30'),
    (500919,1576,'RWF','2024-05-28'), (500920,1576,'RWF','2025-04-26'), (500921,1577,'RWF','2024-09-20'), (500922,1578,'RWF','2026-02-03'), (500923,1579,'RWF','2025-06-12'), (500924,1579,'RWF','2026-08-10'),
    (500925,1579,'RWF','2025-09-09'), (500926,1580,'RWF','2025-02-09'), (500927,1580,'RWF','2026-03-13'), (500928,1581,'USD','2025-08-23'), (500929,1582,'USD','2023-07-14'), (500930,1583,'RWF','2026-05-30'),
    (500931,1584,'RWF','2025-05-25'), (500932,1584,'RWF','2026-02-15'), (500933,1585,'RWF','2026-04-15'), (500934,1585,'RWF','2026-08-10'), (500935,1586,'RWF','2025-03-09'), (500936,1586,'RWF','2025-11-29'),
    (500937,1586,'RWF','2026-05-24'), (500938,1587,'RWF','2023-01-02'), (500939,1588,'RWF','2024-08-05'), (500940,1589,'RWF','2026-05-21'), (500941,1589,'RWF','2026-08-10'), (500942,1590,'RWF','2024-03-08'),
    (500943,1590,'RWF','2024-06-20'), (500944,1591,'RWF','2023-08-01'), (500945,1592,'RWF','2024-01-11'), (500946,1593,'RWF','2024-12-05'), (500947,1593,'RWF','2025-12-31'), (500949,1594,'RWF','2024-01-02'),
    (500950,1595,'RWF','2025-12-30'), (500951,1595,'RWF','2026-08-10'), (500952,1596,'RWF','2025-09-24'), (500953,1596,'RWF','2026-08-10'), (500954,1596,'USD','2026-08-10'), (500955,1597,'USD','2025-04-09'),
    (500956,1598,'RWF','2023-06-09'), (500957,1599,'RWF','2026-04-02'), (500958,1600,'RWF','2023-10-15'), (500959,1601,'RWF','2025-06-12'), (500960,1602,'RWF','2025-06-15'), (500961,1603,'RWF','2023-07-12'),
    (500962,1604,'RWF','2026-05-31'), (500963,1604,'RWF','2026-08-10'), (500964,1604,'RWF','2026-08-10'), (500965,1605,'RWF','2023-10-23'), (500966,1606,'RWF','2024-10-03'), (500967,1607,'USD','2023-10-23'),
    (500968,1607,'RWF','2024-11-08'), (500969,1608,'RWF','2025-04-28'), (500970,1609,'RWF','2025-03-16'), (500971,1610,'RWF','2024-05-08'), (500972,1611,'USD','2024-09-04'), (500973,1612,'RWF','2025-06-01'),
    (500974,1613,'RWF','2026-05-15'), (500975,1614,'RWF','2024-04-30'), (500976,1614,'RWF','2025-08-11'), (500977,1615,'RWF','2024-03-09'), (500978,1616,'RWF','2025-01-07'), (500979,1617,'USD','2024-09-03'),
    (500980,1617,'RWF','2025-09-27'), (500981,1618,'RWF','2025-12-26'), (500982,1618,'RWF','2026-04-23'), (500983,1619,'RWF','2024-06-29'), (500984,1620,'RWF','2023-06-20'), (500985,1621,'RWF','2024-11-11'),
    (500986,1622,'RWF','2025-12-26'), (500987,1623,'RWF','2025-11-01'), (500988,1624,'RWF','2024-10-17'), (500989,1625,'USD','2025-05-15'), (500990,1626,'RWF','2024-06-19'), (500991,1626,'RWF','2025-10-12'),
    (500992,1627,'RWF','2023-06-30'), (500993,1627,'RWF','2024-02-22'), (500994,1628,'USD','2026-02-09'), (500995,1629,'USD','2024-04-16'), (500996,1629,'RWF','2024-07-23'), (500997,1630,'RWF','2026-05-09'),
    (500998,1630,'RWF','2026-08-10'), (500999,1631,'RWF','2024-06-17'), (501000,1632,'RWF','2024-02-10'), (501001,1633,'RWF','2025-12-03'), (501002,1634,'RWF','2024-07-05'), (501004,1635,'RWF','2024-05-13'),
    (501005,1635,'RWF','2025-04-27'), (501006,1636,'RWF','2025-07-29'), (501007,1637,'RWF','2023-07-07'), (501008,1637,'RWF','2024-07-26'), (501009,1637,'USD','2024-07-04'), (501010,1638,'RWF','2024-06-14'),
    (501011,1638,'RWF','2025-09-03'), (501012,1639,'RWF','2025-10-25'), (501013,1639,'RWF','2026-08-10'), (501014,1640,'RWF','2023-01-10'), (501015,1640,'RWF','2023-02-25'), (501016,1641,'RWF','2024-07-01'),
    (501017,1642,'RWF','2024-08-23'), (501018,1642,'USD','2024-09-29'), (501019,1643,'RWF','2024-11-27'), (501020,1643,'RWF','2026-03-29'), (501021,1643,'RWF','2026-04-04'), (501022,1644,'RWF','2026-06-12'),
    (501023,1644,'RWF','2026-08-10'), (501024,1645,'RWF','2024-01-01'), (501026,1647,'RWF','2024-09-29'), (501027,1647,'RWF','2025-12-18'), (501028,1648,'RWF','2026-01-26'), (501029,1649,'RWF','2024-04-28'),
    (501030,1649,'USD','2025-05-28'), (501031,1650,'RWF','2023-06-19'), (501032,1651,'RWF','2025-12-25'), (501033,1651,'RWF','2026-08-10'), (501034,1652,'RWF','2023-08-05'), (501035,1652,'RWF','2023-12-02'),
    (501036,1653,'RWF','2023-04-17'), (501037,1654,'RWF','2024-12-30'), (501038,1654,'RWF','2025-12-13'), (501039,1655,'RWF','2024-04-06'), (501040,1656,'RWF','2024-11-25'), (501042,1657,'USD','2026-01-05'),
    (501043,1658,'RWF','2025-05-27'), (501044,1659,'RWF','2026-01-28'), (501045,1660,'RWF','2024-08-14'), (501046,1660,'RWF','2025-01-15'), (501047,1661,'RWF','2026-04-20'), (501048,1662,'RWF','2024-11-28'),
    (501049,1662,'RWF','2026-04-07'), (501050,1662,'RWF','2025-05-13'), (501051,1663,'RWF','2023-11-29'), (501052,1664,'USD','2023-05-11'), (501053,1664,'RWF','2024-03-02'), (501054,1665,'RWF','2025-05-29'),
    (501055,1665,'RWF','2026-07-03'), (501056,1666,'RWF','2023-01-30'), (501057,1667,'USD','2025-04-05'), (501058,1668,'RWF','2024-02-21'), (501059,1669,'USD','2026-04-28'), (501060,1670,'RWF','2026-01-13'),
    (501061,1671,'USD','2026-02-06'), (501062,1672,'RWF','2024-12-04'), (501063,1673,'RWF','2024-04-26'), (501064,1674,'RWF','2025-01-04'), (501065,1674,'RWF','2025-04-22'), (501066,1675,'RWF','2026-02-12'),
    (501067,1676,'RWF','2025-03-16'), (501068,1677,'RWF','2025-01-15'), (501069,1678,'RWF','2024-12-05'), (501070,1679,'USD','2025-03-09'), (501071,1679,'RWF','2025-07-13'), (501072,1680,'RWF','2024-12-09'),
    (501073,1680,'RWF','2025-12-30'), (501074,1681,'RWF','2024-11-05'), (501075,1681,'RWF','2025-05-19'), (501076,1682,'RWF','2024-03-16'), (501078,1683,'RWF','2026-08-10'), (501079,1684,'RWF','2026-01-01'),
    (501081,1685,'RWF','2023-08-21'), (501082,1685,'USD','2023-11-24'), (501083,1686,'RWF','2025-07-25'), (501084,1686,'RWF','2026-01-23'), (501085,1686,'USD','2025-11-26'), (501086,1687,'RWF','2023-03-02'),
    (501087,1687,'RWF','2024-08-03'), (501088,1688,'RWF','2024-08-14'), (501089,1688,'RWF','2025-07-15'), (501090,1689,'RWF','2024-04-23'), (501091,1689,'RWF','2025-03-13'), (501092,1690,'RWF','2025-03-05'),
    (501093,1690,'RWF','2025-10-27'), (501094,1691,'USD','2026-05-21'), (501095,1692,'USD','2026-06-27'), (501096,1692,'RWF','2026-08-10'), (501097,1693,'RWF','2026-06-02'), (501098,1693,'USD','2026-08-10'),
    (501099,1693,'RWF','2026-08-10'), (501100,1694,'USD','2023-08-14'), (501101,1694,'RWF','2023-11-02'), (501102,1695,'RWF','2025-03-28'), (501103,1696,'RWF','2023-08-17'), (501104,1696,'RWF','2024-03-02'),
    (501105,1697,'RWF','2023-01-09'), (501106,1698,'RWF','2024-07-22'), (501107,1698,'RWF','2024-12-30'), (501108,1699,'RWF','2024-01-25'), (501109,1700,'RWF','2025-09-01'), (501111,1702,'RWF','2024-02-29'),
    (501112,1702,'RWF','2025-02-22'), (501113,1703,'RWF','2025-02-20'), (501114,1704,'RWF','2025-11-23'), (501115,1704,'RWF','2026-03-10'), (501116,1705,'USD','2023-10-10'), (501117,1706,'RWF','2024-07-01'),
    (501118,1707,'RWF','2024-12-01'), (501119,1708,'USD','2024-06-25'), (501120,1708,'RWF','2025-11-14'), (501121,1708,'RWF','2024-11-19'), (501122,1709,'RWF','2025-08-06'), (501123,1710,'RWF','2025-03-16'),
    (501124,1710,'RWF','2026-07-01'), (501125,1711,'RWF','2024-12-07'), (501126,1711,'RWF','2025-08-20'), (501127,1712,'RWF','2025-09-19'), (501128,1712,'RWF','2026-07-11'), (501129,1713,'RWF','2023-11-12'),
    (501131,1714,'RWF','2026-08-10'), (501132,1714,'RWF','2026-07-22'), (501133,1715,'RWF','2025-04-25'), (501134,1716,'RWF','2024-12-08'), (501135,1717,'RWF','2024-03-24'), (501136,1717,'RWF','2024-06-27'),
    (501137,1717,'RWF','2025-03-04'), (501138,1718,'RWF','2024-05-09'), (501139,1719,'RWF','2025-09-03'), (501140,1719,'RWF','2025-11-25'), (501141,1719,'RWF','2026-02-22'), (501142,1720,'RWF','2023-04-18'),
    (501143,1720,'RWF','2024-07-21'), (501144,1721,'USD','2024-01-20'), (501145,1722,'RWF','2024-04-11'), (501146,1723,'RWF','2025-08-02'), (501147,1724,'RWF','2025-03-03'), (501148,1725,'RWF','2025-06-20'),
    (501149,1726,'RWF','2026-06-25'), (501150,1727,'RWF','2024-05-23'), (501151,1727,'RWF','2024-10-19'), (501152,1728,'RWF','2025-06-05'), (501153,1729,'USD','2025-11-08'), (501154,1730,'USD','2024-05-05'),
    (501155,1730,'RWF','2025-04-11'), (501156,1731,'RWF','2024-06-08'), (501157,1732,'RWF','2025-11-08'), (501158,1732,'RWF','2026-08-10'), (501159,1733,'RWF','2023-02-22'), (501160,1733,'RWF','2023-06-23'),
    (501161,1734,'RWF','2024-03-24'), (501162,1734,'RWF','2024-09-17'), (501163,1735,'RWF','2024-01-27'), (501164,1735,'RWF','2025-06-10'), (501165,1736,'RWF','2026-03-17'), (501166,1737,'USD','2023-05-25'),
    (501167,1738,'RWF','2024-07-06'), (501168,1738,'RWF','2025-08-17'), (501169,1738,'RWF','2025-06-27'), (501170,1739,'USD','2024-03-30'), (501171,1739,'RWF','2025-03-27'), (501172,1740,'RWF','2023-04-01'),
    (501173,1740,'RWF','2024-06-02'), (501174,1740,'RWF','2023-11-27'), (501175,1741,'RWF','2024-09-27'), (501176,1741,'RWF','2025-01-24'), (501177,1742,'USD','2025-10-03'), (501178,1742,'RWF','2026-08-10'),
    (501179,1743,'RWF','2025-01-14'), (501181,1744,'RWF','2025-04-13'), (501182,1744,'RWF','2026-06-16'), (501183,1744,'USD','2025-07-25'), (501184,1745,'RWF','2026-01-21'), (501185,1745,'RWF','2026-08-10'),
    (501186,1746,'RWF','2023-10-19'), (501187,1747,'RWF','2024-01-29'), (501188,1748,'RWF','2025-01-10'), (501189,1749,'USD','2024-01-26'), (501190,1750,'RWF','2024-02-11'), (501191,1751,'RWF','2024-12-15'),
    (501192,1752,'RWF','2023-05-09'), (501193,1753,'RWF','2024-06-29'), (501194,1754,'RWF','2026-04-02'), (501195,1755,'RWF','2026-06-03'), (501196,1756,'RWF','2024-08-10'), (501197,1756,'RWF','2025-10-25'),
    (501198,1756,'RWF','2025-02-21'), (501199,1757,'RWF','2024-03-15'), (501200,1757,'RWF','2025-04-25'), (501201,1758,'RWF','2025-11-20'), (501202,1758,'RWF','2026-01-21'), (501203,1759,'RWF','2023-10-28'),
    (501204,1759,'RWF','2024-05-05'), (501205,1760,'RWF','2024-12-20'), (501206,1760,'RWF','2025-02-16'), (501207,1761,'RWF','2025-07-08'), (501208,1761,'RWF','2026-08-10'), (501210,1763,'RWF','2025-08-23'),
    (501211,1763,'USD','2026-08-10'), (501212,1764,'RWF','2025-01-17'), (501213,1764,'RWF','2025-03-27'), (501214,1765,'RWF','2025-01-21'), (501215,1765,'USD','2025-06-22'), (501216,1766,'RWF','2024-09-28'),
    (501217,1766,'RWF','2024-11-03'), (501218,1767,'USD','2026-01-14'), (501219,1767,'RWF','2026-08-10'), (501220,1768,'RWF','2024-02-23'), (501221,1768,'RWF','2025-01-16'), (501222,1769,'RWF','2024-06-14'),
    (501223,1769,'RWF','2024-07-16'), (501224,1770,'RWF','2025-02-04'), (501225,1770,'RWF','2025-03-15'), (501226,1770,'RWF','2026-01-03'), (501227,1771,'RWF','2023-11-23'), (501228,1771,'RWF','2024-05-05'),
    (501229,1772,'RWF','2026-05-16'), (501230,1773,'USD','2026-04-12'), (501231,1774,'RWF','2024-01-16'), (501232,1775,'USD','2023-03-02'), (501233,1775,'RWF','2023-04-12'), (501234,1776,'USD','2026-02-09'),
    (501235,1777,'RWF','2024-11-23'), (501236,1777,'RWF','2026-04-13'), (501239,1780,'RWF','2024-11-25'), (501240,1780,'RWF','2025-12-05'), (501241,1781,'RWF','2024-11-05'), (501242,1781,'RWF','2025-06-09'),
    (501243,1782,'RWF','2026-03-11'), (501244,1783,'RWF','2024-11-06'), (501245,1783,'RWF','2025-02-10'), (501246,1784,'RWF','2024-12-20'), (501247,1785,'RWF','2026-06-05'), (501248,1786,'RWF','2025-10-26'),
    (501249,1786,'RWF','2026-08-10'), (501250,1787,'RWF','2024-02-27'), (501251,1787,'RWF','2024-04-04'), (501252,1788,'RWF','2023-08-10'), (501253,1788,'USD','2023-11-20'), (501254,1789,'RWF','2023-09-28'),
    (501255,1790,'RWF','2026-03-16'), (501256,1791,'USD','2023-08-27'), (501257,1792,'USD','2024-06-25'), (501258,1793,'RWF','2024-09-23'), (501259,1794,'RWF','2023-09-28'), (501260,1795,'RWF','2025-08-20'),
    (501261,1796,'RWF','2026-06-01'), (501262,1796,'RWF','2026-08-10'), (501263,1796,'RWF','2026-07-12'), (501264,1797,'USD','2025-03-20'), (501265,1797,'RWF','2026-02-13'), (501266,1797,'RWF','2026-01-23'),
    (501267,1798,'RWF','2026-05-11'), (501268,1798,'RWF','2026-08-10'), (501270,1799,'RWF','2023-09-14'), (501271,1800,'RWF','2024-12-27'), (501272,1800,'RWF','2025-10-20');

-- Users
INSERT INTO users (internet_user_id, customer_id, username, registration_date, user_status)
SELECT
    20000 + row_number() OVER (ORDER BY c.customer_id) AS internet_user_id,
    c.customer_id,
    lower(c.first_name || '.' || c.last_name) || c.customer_id::TEXT AS username,
    reg.registration_date,
    CASE WHEN st.r < 0.85 THEN 'ACTIVE'
         WHEN st.r < 0.96 THEN 'INACTIVE'
         ELSE                  'LOCKED'
    END AS user_status
FROM cbs_customer_reference c
CROSS JOIN LATERAL (
    SELECT c.cbs_registration_date
           + (power(seeded_value('ib-reg-' || c.customer_id), 0.80)
              * GREATEST(1, (DATE '2026-08-10' - c.cbs_registration_date)))::INT AS registration_date
) AS reg
CROSS JOIN LATERAL (
    SELECT seeded_value('ib-status-' || c.customer_id) AS r
) AS st
WHERE EXISTS (SELECT 1 FROM cbs_account_reference a WHERE a.customer_id = c.customer_id)
  AND seeded_value('ib-enrol-' || c.customer_id) <
      CASE c.customer_segment
          WHEN 'Corporate' THEN 0.90
          WHEN 'SME'       THEN 0.80
          ELSE                  0.60
      END;

-- logins
INSERT INTO login_activity (login_id, internet_user_id, login_timestamp, login_status, ip_address, device_type)
WITH u AS (
    SELECT internet_user_id,
           registration_date,
           user_status,
           GREATEST(1, DATE '2026-08-15' - registration_date) AS tenure_days,
           (0.20 + power(seeded_value('ib-intensity-' || internet_user_id), 2.0) * 3.0)
             * CASE user_status
                   WHEN 'ACTIVE'   THEN 1.00
                   WHEN 'INACTIVE' THEN 0.25
                   ELSE                 0.45
               END AS intensity
    FROM users
),
scaling AS (
    SELECT 14000.0 / sum(tenure_days * intensity) AS k FROM u
),
with_amounts AS (
    SELECT u.*, GREATEST(2, round(u.tenure_days * u.intensity * c.k))::INT AS login_count
    FROM u CROSS JOIN scaling c
)
SELECT
    5000000 + row_number() OVER (ORDER BY lt.login_timestamp, s.internet_user_id, g.seq) AS login_id,
    s.internet_user_id,
    lt.login_timestamp,
    CASE WHEN seeded_value('ib-lstat-' || s.internet_user_id || '-' || g.seq)
              < CASE s.user_status WHEN 'LOCKED' THEN 0.35 ELSE 0.10 END
         THEN 'FAILED'
         ELSE 'SUCCESS'
    END AS login_status,
    ip.ip_address,
    dv.device_type
FROM with_amounts AS s
CROSS JOIN LATERAL generate_series(1, s.login_count) AS g(seq)
CROSS JOIN LATERAL (
    SELECT s.registration_date::TIMESTAMP
           + (seeded_value('ib-lday-' || s.internet_user_id || '-' || g.seq) * s.tenure_days)::INT
             * INTERVAL '1 day'
           + ((7 + floor(seeded_value('ib-lhour-' || s.internet_user_id || '-' || g.seq) * 15))::INT * 3600
              + (seeded_value('ib-lsec-' || s.internet_user_id || '-' || g.seq) * 3599)::INT)
             * INTERVAL '1 second'
           AS login_timestamp
) AS lt
CROSS JOIN LATERAL (
    SELECT CASE WHEN seeded_value('ib-iphome-' || s.internet_user_id || '-' || g.seq) < 0.70
                THEN 'home-' || s.internet_user_id
                ELSE 'away-' || s.internet_user_id || '-' || g.seq
           END AS ip_seed
) AS sd
CROSS JOIN LATERAL (
    SELECT CASE
             WHEN q.r < 0.50 THEN '41.'  || (74  + q.o1 % 12) || '.' || q.o2 || '.' || q.o3
             WHEN q.r < 0.78 THEN '196.' || (49  + q.o1 %  8) || '.' || q.o2 || '.' || q.o3
             WHEN q.r < 0.90 THEN '105.' || (178 + q.o1 %  6) || '.' || q.o2 || '.' || q.o3
             ELSE                 '10.'  || (q.o1 % 256)      || '.' || q.o2 || '.' || q.o3
           END AS ip_address
    FROM (
        SELECT seeded_value('ib-ipk-' || sd.ip_seed)                    AS r,
               floor(seeded_value('ib-ip1-' || sd.ip_seed) * 256)::INT  AS o1,
               floor(seeded_value('ib-ip2-' || sd.ip_seed) * 256)::INT  AS o2,
               1 + floor(seeded_value('ib-ip3-' || sd.ip_seed) * 254)::INT AS o3
    ) AS q
) AS ip
CROSS JOIN LATERAL (
    SELECT (ARRAY['DESKTOP','DESKTOP','DESKTOP','DESKTOP','LAPTOP','LAPTOP',
                  'LAPTOP','TABLET','MOBILE_BROWSER','MOBILE_BROWSER'])[
               CASE WHEN seeded_value('ib-devswitch-' || s.internet_user_id || '-' || g.seq) < 0.80
                    THEN 1 + floor(seeded_value('ib-devprimary-' || s.internet_user_id) * 10)::INT
                    ELSE 1 + floor(seeded_value('ib-devalt-' || s.internet_user_id || '-' || g.seq) * 10)::INT
               END] AS device_type
) AS dv;

-- Sessions
INSERT INTO sessions (session_id, internet_user_id, session_start, session_end,
                      session_duration_seconds, device_type)
SELECT
    6000000 + row_number() OVER (ORDER BY x.session_start, x.login_id) AS session_id,
    x.internet_user_id,
    x.session_start,
    x.session_start + x.duration_seconds * INTERVAL '1 second' AS session_end,
    x.duration_seconds,
    x.device_type
FROM (
    SELECT w.*,
           GREATEST(1, LEAST(w.raw_duration, w.seconds_to_next_login - 1))::INT
               AS duration_seconds
    FROM (
        SELECT la.login_id,
               la.internet_user_id,
               la.device_type,
               la.login_timestamp AS session_start,
               (30 + power(seeded_value('ib-dur-' || la.login_id), 2.5) * 1770
                     * CASE la.device_type
                           WHEN 'DESKTOP'        THEN 1.20
                           WHEN 'LAPTOP'         THEN 1.00
                           WHEN 'TABLET'         THEN 0.75
                           ELSE                       0.55
                       END)::INT AS raw_duration,
               COALESCE(
                   EXTRACT(EPOCH FROM (
                       LEAD(la.login_timestamp) OVER (PARTITION BY la.internet_user_id
                                                      ORDER BY la.login_timestamp)
                       - la.login_timestamp))::INT,
                   2147483647) AS seconds_to_next_login
        FROM login_activity la
        WHERE la.login_status = 'SUCCESS'
          AND seeded_value('ib-sess-' || la.login_id) < 0.92
    ) AS w
) AS x;

-- Transactions
INSERT INTO transactions (internet_transaction_id, internet_user_id, customer_id, account_id,
                          transaction_type, transaction_amount, currency,
                          transaction_timestamp, transaction_status)
SELECT
    7000000 + row_number() OVER (ORDER BY ts.transaction_timestamp, s.session_id, g.seq)
        AS internet_transaction_id,
    s.internet_user_id,
    u.customer_id,
    acc.account_id,
    tt.transaction_type,
    ROUND(
        (CASE WHEN acc.currency = 'USD' THEN amt.amount_rwf / 1300.0 ELSE amt.amount_rwf END)::NUMERIC,
        CASE WHEN acc.currency = 'USD' THEN 2 ELSE 0 END
    ) AS transaction_amount,
    acc.currency,
    ts.transaction_timestamp,
    CASE WHEN stx.r < 0.94 THEN 'COMPLETED'
         WHEN stx.r < 0.97 THEN 'PENDING'
         ELSE                   'FAILED'
    END AS transaction_status
FROM sessions s
JOIN users u ON u.internet_user_id = s.internet_user_id
CROSS JOIN LATERAL generate_series(
    1,
    CASE WHEN seeded_value('ib-txn-n-' || s.session_id) < 0.40 THEN 1
         WHEN seeded_value('ib-txn-n-' || s.session_id) < 0.52 THEN 2
         ELSE 0
    END
) AS g(seq)
CROSS JOIN LATERAL (
    SELECT ar.account_id, ar.currency
    FROM cbs_account_reference ar
    WHERE ar.customer_id = u.customer_id
    ORDER BY md5(ar.account_id::TEXT || '-' || s.session_id::TEXT)
    LIMIT 1
) AS acc
CROSS JOIN LATERAL (
    SELECT CASE WHEN z.r < 0.55 THEN 'TRANSFER'
                WHEN z.r < 0.80 THEN 'BILL_PAYMENT'
                ELSE                 'BENEFICIARY_TRANSFER'
           END AS transaction_type
    FROM (SELECT seeded_value('ib-txn-type-' || s.session_id || '-' || g.seq) AS r) AS z
) AS tt
CROSS JOIN LATERAL (
    SELECT CASE tt.transaction_type
             WHEN 'TRANSFER'             THEN  5000 + power(seeded_value('ib-txn-amt-' || s.session_id || '-' || g.seq), 2.2) * 1495000
             WHEN 'BENEFICIARY_TRANSFER' THEN 10000 + power(seeded_value('ib-txn-amt-' || s.session_id || '-' || g.seq), 2.2) *  990000
             ELSE                              2000 + power(seeded_value('ib-txn-amt-' || s.session_id || '-' || g.seq), 2.2) *  298000
           END AS amount_rwf
) AS amt
CROSS JOIN LATERAL (
    SELECT s.session_start
           + (seeded_value('ib-txn-t-' || s.session_id || '-' || g.seq) * s.session_duration_seconds)::INT
             * INTERVAL '1 second' AS transaction_timestamp
) AS ts
CROSS JOIN LATERAL (
    SELECT seeded_value('ib-txn-st-' || s.session_id || '-' || g.seq) AS r
) AS stx;

-- Payments
INSERT INTO payments (payment_id, internet_user_id, customer_id, account_id,
                      payment_type, payment_amount, currency, payment_timestamp, payment_status)
SELECT
    8000000 + row_number() OVER (ORDER BY ts.payment_timestamp, s.session_id) AS payment_id,
    s.internet_user_id,
    u.customer_id,
    acc.account_id,
    pt.payment_type,
    ROUND(
        (CASE WHEN acc.currency = 'USD' THEN amt.amount_rwf / 1300.0 ELSE amt.amount_rwf END)::NUMERIC,
        CASE WHEN acc.currency = 'USD' THEN 2 ELSE 0 END
    ) AS payment_amount,
    acc.currency,
    ts.payment_timestamp,
    CASE WHEN stx.r < 0.95 THEN 'COMPLETED'
         WHEN stx.r < 0.98 THEN 'PENDING'
         ELSE                   'FAILED'
    END AS payment_status
FROM sessions s
JOIN users u ON u.internet_user_id = s.internet_user_id
CROSS JOIN LATERAL (
    SELECT ar.account_id, ar.currency
    FROM cbs_account_reference ar
    WHERE ar.customer_id = u.customer_id
    ORDER BY md5(ar.account_id::TEXT || '-pay-' || s.session_id::TEXT)
    LIMIT 1
) AS acc
CROSS JOIN LATERAL (
    SELECT CASE WHEN z.r < 0.40 THEN 'UTILITY'
                WHEN z.r < 0.70 THEN 'AIRTIME'
                WHEN z.r < 0.85 THEN 'SCHOOL_FEES'
                ELSE                 'INSURANCE'
           END AS payment_type
    FROM (SELECT seeded_value('ib-pay-type-' || s.session_id) AS r) AS z
) AS pt
CROSS JOIN LATERAL (
    SELECT CASE pt.payment_type
             WHEN 'UTILITY'     THEN  3000 + power(seeded_value('ib-pay-amt-' || s.session_id), 2.0) * 147000
             WHEN 'AIRTIME'     THEN   500 + power(seeded_value('ib-pay-amt-' || s.session_id), 2.0) *  19500
             WHEN 'SCHOOL_FEES' THEN 50000 + power(seeded_value('ib-pay-amt-' || s.session_id), 2.0) * 950000
             ELSE                    20000 + power(seeded_value('ib-pay-amt-' || s.session_id), 2.0) * 480000
           END AS amount_rwf
) AS amt
CROSS JOIN LATERAL (
    SELECT s.session_start
           + (seeded_value('ib-pay-t-' || s.session_id) * s.session_duration_seconds)::INT
             * INTERVAL '1 second' AS payment_timestamp
) AS ts
CROSS JOIN LATERAL (
    SELECT seeded_value('ib-pay-st-' || s.session_id) AS r
) AS stx
WHERE seeded_value('ib-pay-n-' || s.session_id) < 0.24;

-- fill in users.last_login
UPDATE users u
SET last_login = x.last_success,
    updated_at = CURRENT_TIMESTAMP
FROM (
    SELECT internet_user_id, max(login_timestamp) AS last_success
    FROM login_activity
    WHERE login_status = 'SUCCESS'
    GROUP BY internet_user_id
) AS x
WHERE x.internet_user_id = u.internet_user_id;

-- reset the id counters
DO $do$
BEGIN
    PERFORM setval(pg_get_serial_sequence('users',          'internet_user_id'),        (SELECT max(internet_user_id)        FROM users));
    PERFORM setval(pg_get_serial_sequence('login_activity', 'login_id'),                (SELECT max(login_id)                FROM login_activity));
    PERFORM setval(pg_get_serial_sequence('sessions',       'session_id'),              (SELECT max(session_id)              FROM sessions));
    PERFORM setval(pg_get_serial_sequence('transactions',   'internet_transaction_id'), (SELECT max(internet_transaction_id) FROM transactions));
    PERFORM setval(pg_get_serial_sequence('payments',       'payment_id'),              (SELECT max(payment_id)              FROM payments));
END
$do$;

DROP FUNCTION IF EXISTS seeded_value(TEXT);

COMMIT;

ANALYZE;
