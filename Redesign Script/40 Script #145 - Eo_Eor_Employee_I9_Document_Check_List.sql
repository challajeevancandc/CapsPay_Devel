CREATE TABLE CapsPay.Eo_Eor_Employee_I9_Document_Check_List
(Eor_Employee_I9_Document_Check_List_Id SMALLINT IDENTITY PRIMARY KEY,
 Document_Id VARCHAR(10),
 Document_Description VARCHAR(2000),
 Is_Mandatory BIT,
 List_Type VARCHAR(1),
 Is_Deleted BIT,
 Updated_By INT,
 Updated_ON DATETIME)


INSERT INTO CapsPay.Eo_Eor_Employee_I9_Document_Check_List
SELECT 'A01' As Document_Id, 'A01 - U.S. Passport (unexpired or expired)' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A02' As Document_Id, 'A02 - Certificate of U.S. Citizenship (From N-560 or N-561)' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A03' As Document_Id, 'A03 - Certificate of Naturalization (Form N-550 or N-570)' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A04' As Document_Id, 'A04 - Unexpired foreign passport, with I551 stamp or attached Form I-94 indicating unexpired employment autorization' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A05' As Document_Id, 'A05 - Permanent Resident Card or Alien Registration Receipt Card with photograph (Form I-151 or I-551)' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A06' As Document_Id, 'A06 - Unexpired Temporary Resident Card (Form I-688)' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A07' As Document_Id, 'A07 - Unexpired Employment Authorization Card (Form I-688A)' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A08' As Document_Id, 'A08 - Unexpired Reentry Permit (Form I-327)' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A09' As Document_Id, 'A09 - Unexpired Refugee Travel Document (Form I-571)' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'A10' As Document_Id, 'A10 - Unexpired Employment Authorization Document issued by DHS that contains a photograph (Form I-688B)' As Document_Description,1 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'N00' As Document_Id, 'N00 - Corp Loan Out, No I9 Required' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'N01' As Document_Id, 'N01 - Residuals Employees, No I9 Required' As Document_Description,0 As Is_Mandatory,'A' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B01' As Document_Id, 'B01 - Driver''s license or ID card issued by a state or outlying possession of the United States provided it contains a photograph or information such as a name, date of birth, gender, height, eye color and address' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B02' As Document_Id, 'B02 - ID card issued by federal, state or local government agencies or entities, provided it contains a photograph or information such as a name, date of birth, gender, height, eye color and address' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B03' As Document_Id, 'B03 - School ID card with a photograph' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B04' As Document_Id, 'B04 - Voter''s registration card' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B05' As Document_Id, 'B05 - U.S. Military card or draft record' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B06' As Document_Id, 'B06 - Military dependent''s ID card' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B07' As Document_Id, 'B07 - U.S. Coast Guard Merchant Mariner Card' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B08' As Document_Id, 'B08 - Native American tribal document' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B09' As Document_Id, 'B09 - Driver license issued by a Canadian government authority' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B10' As Document_Id, 'B10 - School record or report card' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B11' As Document_Id, 'B11 - Clinic, doctor or hospital record' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'B12' As Document_Id, 'B12 - Day-care or nursery school record' As Document_Description,0 As Is_Mandatory,'B' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C01' As Document_Id, 'C01 - U.S. social security card issued by the Social Security Administration (other than a card stating it is not valid for employment)' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C02' As Document_Id, 'C02 - Certification of Birth Abroad issued by the Department of State (Form FS-545 or Form DS-1350)' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C03' As Document_Id, 'C03 - Original or certified copy of a birth certificate issued by a state, county, municipal authority or outlying possession of the United States bearing an official seal' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C04' As Document_Id, 'C04 - Native American tribal document' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C05' As Document_Id, 'C05 - U.S. Citizen ID Card (Form I-197)' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C06' As Document_Id, 'C06 - ID Card for use of Resident Citizen in the United States (Form I-179)' As Document_Description,0 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On
Union ALL
Select 'C07' As Document_Id, 'C07 - Unexpired employment authorization document issued by DHS (other than those listed under List A)' As Document_Description,1 As Is_Mandatory,'C' As List_Type,0 As Deleted,4756 As Updated_By, GetDate() As Updated_On