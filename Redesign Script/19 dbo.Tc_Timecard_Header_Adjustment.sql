/* Below batches has timecard_adjusted_from_id is null but are adjustments
150171,
147335,
134261*/


CREATE TABLE dbo.Tc_Timecard_Header_Adjustment
(Timecard_Header_Adjustment_Id INT IDENTITY,
Timecard_Header_Id BIGINT,
Is_Negative_Adjustment BIT DEFAULT 0,
Is_Adjust_Billing bit DEFAULT 0,
Is_Adjust_EOR bit DEFAULT 0,
Is_Void_Check bit DEFAULT 0,
Is_Net_Returned bit DEFAULT 0,
Is_Adjust_Orig_Geocode bit DEFAULT 0,
Is_Adjust_Orig_Fed_State_W4 bit DEFAULT 0,
Is_Adjust_Pending_EOR_Tax bit DEFAULT 0,
Is_Check_Reissue bit DEFAULT 0,
Is_Force_Mtf_Refund bit DEFAULT 0,
Is_Force_Garnishments_Refund bit DEFAULT 0,
Adjustment_Type VARCHAR(15),
Void_Type VARCHAR(10),
Is_Deleted bit DEFAULT 0,
Update_Count int,
Created_By int,
Created_On datetime,
Updated_By INT,
Updated_On DATETIME
     CONSTRAINT [PK_Tc_Timecard_Header_Adjustment] PRIMARY KEY CLUSTERED ( [Timecard_Header_Adjustment_Id] ASC )WITH (Pad_index = OFF, Statistics_norecompute = OFF, Ignore_dup_key = OFF, Allow_row_locks = On,
     Allow_page_locks = On) ON [PRIMARY]
)
GO

INSERT INTO dbo.Tc_Timecard_Header_Adjustment
        ( Timecard_Header_Id ,
          Is_Negative_Adjustment ,
          Is_Adjust_Billing ,
          Is_Adjust_EOR ,
          Is_Void_Check ,
          Is_Net_Returned ,
          Is_Adjust_Orig_Geocode ,
          Is_Adjust_Orig_Fed_State_W4 ,
          Is_Adjust_Pending_EOR_Tax ,
          Is_Check_Reissue ,
          Is_Force_Mtf_Refund ,
	  Is_Force_Garnishments_Refund,
          Adjustment_Type ,
          Void_Type ,
          Is_Deleted ,
          Update_Count ,
          Created_By ,
          Created_On ,
          Updated_By ,
          Updated_On
        )
SELECT pc.idtimecard_header,
       pc.is_negative_adjustment,
       pc.is_adjust_billing,
       pc.is_adjust_eor,
       pc.is_void_check,
       pc.is_net_returned,
       pc.is_adjust_orig_geocode,
       pc.is_adjust_orig_fed_state_w4,
       pc.is_adjust_pending_eor_tax,
       pc.is_check_reissue,
       pc.is_force_mtf_refund,
       0 AS Is_Force_Garnishments_Refund,
       pc.adjustment_type,
       pc.void_type,
	  pc.Deleted,
	  pc.update_count,
	  pc.update_user,
	  pc.update_datetime,
	  pc.update_user,
	  pc.update_datetime
FROM   dbo.pc_pay_card pc
WHERE  pc.idpay_card_adjusted_from IS NOT NULL AND pc.Deleted=0
GO