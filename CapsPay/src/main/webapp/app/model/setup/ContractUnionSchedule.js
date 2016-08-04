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
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'isExemptInd',
				type : 'int'
			},
			{
				name : 'isOnCallInd',
				type : 'int'
			},
			{
				name : 'minimumCallHours',
				type : 'float'
			},
			{
				name : 'guaranteeDays',
				type : 'int'
			},
			{
				name : 'guaranteeHours',
				type : 'float'
			},
			{
				name : 'timeCardType',
				type : 'string'
			},
			{
				name : 'timeCardTypeId',
				type : 'int'
			},
			{
				name : 'isWaive2Of150',
				type : 'int'
			},
			{
				name : 'hourlyOTRateCap',
				type : 'float'
			},
			{
				name : 'premiumCapForDay6',
				type : 'float'
			},
			{
				name : 'premiumCapForDay7',
				type : 'float'
			},
			{
				name : 'weeklyCap',
				type : 'float'
			},
			{
				name : 'maximumBasicHourlyRate',
				type : 'float'
			},
			{
				name : 'sumToTotal',
				type : 'string'
			},
			{
				name : 'goldTimePaidGap',
				type : 'float'
			},
			{
				name : 'goldTimeUnPaidGap',
				type : 'float'
			},
			{
				name : 'isOnCallPaySameAsNonExempt',
				type : 'int'
			},
			{
				name : 'isPayGoldOTOnly',
				type : 'int'
			},
			{
				name : 'isOnCallPayMealPenalty',
				type : 'int'
			},
			{
				name : 'isOnCallPayNP',
				type : 'int'
			},
			{
				name : 'isOnCallPayRV',
				type : 'int'
			},
			{
				name : 'maximumMultiplierWhenOTCapReached',
				type : 'float'
			},
			{
				name : 'isWeeklyOT',
				type : 'int'
			},
			{
				name : 'isUseScaleOTRate',
				type : 'int'
			},
			{
				name : 'isOnCallPayLD',
				type : 'int'
			},
			{
				name : 'distantGuaranteeDays',
				type : 'int'
			},
			{
				name : 'distantGuaranteeHours',
				type : 'float'
			},
			{
				name : 'isPayProdFee',
				type : 'int'
			},
			{
				name : 'isPayShortWeekStudio',
				type : 'int'
			},
			{
				name : 'isHideGuaranteeHours',
				type : 'float'
			},
			{
				name : 'isPayAtScaleRate',
				type : 'int'
			},
			{
				name : 'isVenueHighTime',
				type : 'int'
			},
			{
				name : 'isVenueRiggingTime',
				type : 'int'
			},
			{
				name : 'isVenueConstTime',
				type : 'int'
			},
			{
				name : 'isVenueLoadingTime',
				type : 'int'
			},
			{
				name : 'isVenueMaintCostCodeTime',
				type : 'int'
			},
			{
				name : 'venueMaintCostCodeValue',
				type : 'string'
			},
			{
				name : 'isVenueJobTitleDaySplit',
				type : 'int'
			},
			{
				name : 'isPaySecondMeal',
				type : 'int'
			},
			{
				name : 'isPayWeeklyUnWorkedHoursAt1x',
				type : 'int'
			},
			{
				name : 'isAutoApplyWrapGrace',
				type : 'int'
			},
			{
				name : 'isSupressDailyGuaranteeForWeekly',
				type : 'int'
			},
			{
				name : 'isDisplayMPMessage',
				type : 'int'
			},
			{
				name : 'isSuppressMPWaivedMessage',
				type : 'int'
			},
			{
				name : 'isStayOnDay7UntilBreak',
				type : 'int'
			},
			{
				name : 'isSet200After8Hours150x',
				type : 'int'
			},
			{
				name : 'isOneIdleDayBreaksWeek',
				type : 'int'
			},
			{
				name : 'isDisallowPayHourlyOnTimeCard',
				type : 'int'
			},
			{
				name : 'isDisallowPayDailyOnTimeCard',
				type : 'int'
			},
			{
				name : 'isDisallowPayWeeklyOnTimeCard',
				type : 'int'
			},
			{
				name : 'isDisallowPayHourlyGuaranteesOnTimeCard',
				type : 'int'
			},
			{
				name : 'isHideDriveTime',
				type : 'int'
			},
			{
				name : 'isShowDailyRate',
				type : 'int'
			},
			{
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}

	]

});