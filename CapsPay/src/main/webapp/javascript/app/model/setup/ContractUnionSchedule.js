/**
 * setup contract union schedule model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionSchedule', {
	extend : 'Ext.data.Model',
	idProperty : 'contractUnionScheduleId',
	fields : [
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'scheduleCode',
				type : 'string'
			},
			{
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'scheduleId',
				type : 'int'
			},
			{
				name : 'exemptId',
				type : 'int'
			},
			{
				name : 'onCallInd',
				type : 'int'
			},
			{
				name : 'minCallHrs',
				type : 'float'
			},
			{
				name : 'guaranteeDays',
				type : 'int'
			},
			{
				name : 'guaranteeHrs',
				type : 'float'
			},
			{
				name : 'timecardType',
				type : 'string'
			},
			{
				name : 'waive2Of150',
				type : 'int'
			},
			{
				name : 'otHourlyCap',
				type : 'float'
			},
			{
				name : 'premCapDay6',
				type : 'float'
			},
			{
				name : 'premCapDay7',
				type : 'float'
			},
			{
				name : 'weeklyCap',
				type : 'float'
			},
			{
				name : 'maxBasicHourlyRate',
				type : 'float'
			},
			{
				name : 'sumToTotal',
				type : 'string'
			},
			{
				name : 'goldTimePaidGapInterval',
				type : 'float'
			},
			{
				name : 'goldTimeUnPaidGapInterval',
				type : 'float'
			},
			{
				name : 'paySameAsNonExempt',
				type : 'int'
			},
			{
				name : 'payGoldOTOnly',
				type : 'int'
			},
			{
				name : 'payMP',
				type : 'int'
			},
			{
				name : 'payNP',
				type : 'int'
			},
			{
				name : 'payRV',
				type : 'int'
			},
			{
				name : 'maxMultWhenOTCapReached',
				type : 'float'
			},
			{
				name : 'weeklyOT',
				type : 'int'
			},
			{
				name : 'scaleOT',
				type : 'int'
			},
			{
				name : 'payLD',
				type : 'int'
			},
			{
				name : 'distGtyDays',
				type : 'int'
			},
			{
				name : 'distGtyHrs',
				type : 'float'
			},
			{
				name : 'payPF',
				type : 'int'
			},
			{
				name : 'payShrtWkStudio',
				type : 'int'
			},
			{
				name : 'hideGuaranteeHrs',
				type : 'float'
			},
			{
				name : 'payAtScaleRate',
				type : 'int'
			},
			{
				name : 'venueHighTime',
				type : 'int'
			},
			{
				name : 'venueRiggingTime',
				type : 'int'
			},
			{
				name : 'venueConstTime',
				type : 'int'
			},
			{
				name : 'venueLoadingTime',
				type : 'int'
			},
			{
				name : 'venueMaintCostcodeTime',
				type : 'int'
			},
			{
				name : 'venueMaintCostcodeValue',
				type : 'int'
			},
			{
				name : 'venueJobTitleDaySplit',
				type : 'int'
			},
			{
				name : 'pay2ndMeal',
				type : 'int'
			},
			{
				name : 'payWklyUnworkedHrsAt1X',
				type : 'int'
			},
			{
				name : 'autoApplyWrapGrace',
				type : 'int'
			},
			{
				name : 'suppressDailyGuarForWkly',
				type : 'int'
			},
			{
				name : 'displayMPMsg',
				type : 'int'
			},
			{
				name : 'suppressMPWaivedMsg',
				type : 'int'
			},
			{
				name : 'stayOnDay7UntilBreak',
				type : 'int'
			},
			{
				name : 'set200After8hrs150',
				type : 'int'
			},
			{
				name : 'oneIdleDayBreaksWk',
				type : 'int'
			},
			{
				name : 'disallowPayHourly',
				type : 'int'
			},
			{
				name : 'disallowPayDaily',
				type : 'int'
			},
			{
				name : 'disallowPayWeekly',
				type : 'int'
			},
			{
				name : 'disallowHourlyGty',
				type : 'int'
			},
			{
				name : 'hideDriveTime',
				type : 'int'
			},{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}

	]

});