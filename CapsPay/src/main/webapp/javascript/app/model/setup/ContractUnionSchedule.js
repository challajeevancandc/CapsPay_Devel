/**
 * setup contract union schedule model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionSchedule', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'scheduleCode'
	}, {
		name : 'scheduleName'
	}, {
		name : 'description'
	}, {
		name : 'idSchedule'
	}, {
		name : 'updateCount'
	}, {
		name : 'exemptId'
	}, {
		name : 'onCallInd'
	}, {
		name : 'minCallHrs'
	}, {
		name : 'guaranteeDays'
	}, {
		name : 'guaranteeHrs'
	}, {
		name : 'timecardType'
	}, {
		name : 'waive2Of150'
	}, {
		name : 'otHourlyCap'
	}, {
		name : 'premCapDay6'
	}, {
		name : 'premCapDay7'
	}, {
		name : 'weeklyCap'
	}, {
		name : 'maxBasicHourlyRate'
	}, {
		name : 'sumToTotal'
	}, {
		name : 'goldTimePaidGapInterval'
	}, {
		name : 'goldTimeUnPaidGapInterval'
	}

	, {
		name : 'paySameAsNonExempt'
	}, {
		name : 'payGoldOTOnly'
	}, {
		name : 'payMP'
	}, {
		name : 'payNP'
	}, {
		name : 'payRV'
	}, {
		name : 'maxMultWhenOTCapReached'
	}, {
		name : 'weeklyOT'
	}, {
		name : 'scaleOT'
	}, {
		name : 'payLD'
	}, {
		name : 'distGtyDays'
	}

	, {
		name : 'distGtyHrs'
	}, {
		name : 'payPF'
	}, {
		name : 'payShrtWkStudio'
	}, {
		name : 'hideGuaranteeHrs'
	}, {
		name : 'payAtScaleRate'
	}, {
		name : 'venueHighTime'
	}, {
		name : 'venueRiggingTime'
	}, {
		name : 'venueConstTime'
	}, {
		name : 'venueLoadingTime'
	}, {
		name : 'venueMaintCostcodeTime'
	}

	, {
		name : 'venueMaintCostcodeValue'
	}, {
		name : 'venueJobTitleDaySplit'
	}, {
		name : 'pay2ndMeal'
	}, {
		name : 'payWklyUnworkedHrsAt1X'
	}, {
		name : 'autoApplyWrapGrace'
	}, {
		name : 'suppressDailyGuarForWkly'
	}, {
		name : 'displayMPMsg'
	}, {
		name : 'suppressMPWaivedMsg'
	}, {
		name : 'stayOnDay7UntilBreak'
	}, {
		name : 'set200After8hrs150'
	}

	, {
		name : 'oneIdleDayBreaksWk'
	}, {
		name : 'disallowPayHourly'
	}, {
		name : 'disallowPayDaily'
	}, {
		name : 'disallowPayWeekly'
	}, {
		name : 'disallowHourlyGty'
	}, {
		name : 'hideDriveTime'
	},
	{name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    }

	]

});