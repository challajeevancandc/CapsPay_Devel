/**
 * HourTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.HourTimecardGross', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'startOfWeek',
		type : 'string'
	}, {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'workEndDate',
		type : 'string'
	}, {
		name : 'timecardGrossId',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'timecardDayId',
		type : 'int'
	}, {
		name : 'workLocation',
		type : 'string'
	}, {
		name : 'workState',
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'multiplier',
		defaultValue : 100,
		type : 'float'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'contractName',
		type : 'string'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'unionId',
		type : 'string'
	}, {
		name : 'contractUnionScheduleId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'occupationDescription',
		type : 'string'
	}, {
		name : 'isHideRate',
		type : 'int'
	}, {
		name : 'isOverrideSickTimeHours',
		type : 'int'
	}, {
		name : 'calculateRate',
		type : 'float'
	}, {
		name : 'payRate',
		type : 'float'
	}, {
		name : 'hourlyPayRate',
		type : 'float'
	}, {
		name : 'hourlyOTRate',
		type : 'float'
	}, {
		name : 'guaranteeHours',
		type : 'float'
	}, {
		name : 'payUnits',
		type : 'float'
	}, {
		name : 'payTypeId',
		type : 'int'
	}, {
		name : 'payTypeCode',
		/*
		 * persist : false, convert : function(v, record) { return record.get('payType') == "" || Ext.isEmpty('payType') ? "" : record.get('payType') + " - " + record.get('payTypeDescription'); },
		 */
		type : 'string'
	}, {
		name : 'payTypeCodeDescription',
		persist : false,
		type : 'string'
	}, {
		name : 'payType',
		type : 'string'
	}, {
		name : 'payTypeDescription',
		type : 'string'
	}, {
		name : 'scale',
		type : 'float'
	}, {
		name : 'payAmount',
		type : 'float'
	}, {
		name : 'isOverridePayAmount',
		type : 'int'
	}, {
		name : 'pensionHours',
		type : 'float'
	}, {
		name : 'sickTimeHours',
		type : 'float'
	}, {
		name : 'actualWorkHours',
		type : 'float'
	}, {
		name : 'tk1Value',
		type : 'string'
	}, {
		name : 'tk2Value',
		type : 'string'
	}, {
		name : 'tk3Value',
		type : 'string'
	}, {
		name : 'tk4Value',
		type : 'string'
	}, {
		name : 'tk5Value',
		type : 'string'
	}, {
		name : 'tk6Value',
		type : 'string'
	}, {
		name : 'tk7Value',
		type : 'string'
	}, {
		name : 'tk8Value',
		type : 'string'
	}, {
		name : 'tk9Value',
		type : 'string'
	}, {
		name : 'tk10Value',
		type : 'string'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'productionJobNumber',
		type : 'string'
	}, {
		name : 'workZoneId',
		type : 'int'
	}, {
		name : 'workZone',
		type : 'string'
	}, {
		name : 'isProduction',
		type : 'int'
	}, {
		name : 'voucherNumber',
		type : 'string'
	}, /*
		 * { name : 'workStatusId', type : 'int' },
		 */{
		name : 'workStatus',
		type : 'string'
	}, {
		name : 'day',
		type : 'int'
	}, {
		name : 'isMultiple',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isUsage',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isVacation',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isHoliday',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isTaxable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isCompable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isBillable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isActualWork',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'expenseLocation',
		type : 'string'
	}, {
		name : 'isCwftExempt',
		type : 'int'
	}, {
		name : 'revMask',
		type : 'string'
	}, {
		name : 'expMask',
		type : 'string'
	}, {
		name : 'revMaskCorp',
		type : 'string'
	}, {
		name : 'expMaskCorp',
		type : 'string'
	}, {
		name : 'isCommissionable',
		type : 'int'
	}, {
		name : 'isFeesable',
		type : 'int'
	}, {
		name : 'isSupplementalPay',
		type : 'int'
	}, {
		name : 'isMisc',
		type : 'int'
	}, {
		name : 'sortOrder',
		type : 'int'
	}, {
		name : 'isSession',
		type : 'int'
	}, {
		name : 'isExpense',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'string'
	}, {
		name : 'pensionGross',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'pensionUnits',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isRegularPay',
		type : 'int'
	},{
		 name : 'isWorkedHours',
		 type : 'int'
	},{
		name : 'mp1Units',
		type : 'int'
	}, {
		name : 'mp2Units',
		type : 'int'
	}, {
		name : 'isMealCon',
		type : 'string'
	}, {
		name:'isAutoDeductionDefault',
		type:'int'
	}]
});