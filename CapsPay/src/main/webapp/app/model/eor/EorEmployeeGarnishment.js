/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeGarnishment', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeGarnishmentId',
	fields : [{
		name : 'eorEmployeeGarnishmentId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'vendorId',
		type : 'int'
	}, {
		name : 'priority',
		type : 'int'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'expiryDate',
		type : 'string'
	}, {
		name : 'garnishmentTypeId',
		type : 'int'
	}, {
		name : 'garnishmentType',
		type : 'string'
	}, {
		name : 'identifier',
		type : 'string'
	}, {
		name : 'accountNumber',
		type : 'string'
	}, {
		name : 'payWeeklyPeriodAmount',
		type : 'float'
	}, {
		name : 'payBiweeklyPeriodAmount',
		type : 'float'
	}, {
		name : 'paySemiMonthlyPeriodAmount',
		type : 'float'
	}, {
		name : 'payMonthlyPeriodAmount',
		type : 'float'
	}, {
		name : 'payAnnualPeriodAmount',
		type : 'float'
	}, {
		name : 'docId',
		type : 'string'
	}, {
		name : 'inactiveReason',
		type : 'string'
	},{
		name : 'amountDue',
		type : 'float'
	},	 {
		name : 'weeklyAmountDue',
		type : 'float'
	}, {
		name : 'biweeklyAmountDue',
		type : 'float'
	}, {
		name : 'semiMonthlyAmountDue',
		type : 'float'
	}, {
		name : 'monthlyAmountDue',
		type : 'float'
	}, {
		name : 'annualAmountDue',
		type : 'float'
	}, {
		name : 'finalAmount',
		type : 'float'
	}, {
		name : 'startingBalance',
		type : 'float'
	}, {
		name : 'payWeeklyPeriodExemptAmount',
		type : 'float'
	}, {
		name : 'payBiweeklyPeriodExemptAmount',
		type : 'float'
	}, {
		name : 'paySemiMonthlyPeriodExemptAmount',
		type : 'float'
	}, {
		name : 'payMonthlyPeriodExemptAmount',
		type : 'float'
	}, {
		name : 'payAnnualPeriodExemptAmount',
		type : 'float'
	}, {
		name : 'payCycle',
		type : 'string'
	}, {
		name : 'addlStandardDeduction',
		type : 'int'
	}, {
		name : 'filingStatus',
		type : 'string'
	}, {
		name : 'received668D',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'orderIdentifier',
		type : 'string'
	}, {
		name : 'caseIdentifier',
		type : 'string'
	}, {
		name : 'ccpaMax',
		type : 'float'
	}, {
		name : 'exemptPercent',
		type : 'float'
	}, {
		name : 'initialAmount',
		type : 'float'
	}, {
		name : 'multipleOrders',
		type : 'string'
	}, {
		name : 'lumpSumPmt',
		type : 'float'
	}, {
		name : 'excludeS125',
		type : 'int'
	}, {
		name : 'isExclude401K',
		type : 'int'
	}, {
		name : 'maxPeriodPercent',
		type : 'float'
	}, {
		name : 'maxOrderPercent',
		type : 'float'
	}, {
		name : 'isMinimumWageX30',
		type : 'int'
	}, {
		name : 'weeklyMinimumWageMultiplier',
		type : 'int'
	},{
		name : 'biweeklyMinimumWageMultiplier',
		type : 'int'
	},{
		name : 'semiMonthlyMinimumWageMultiplier',
		type : 'int'
	},{
		name : 'monthlyMinimumWageMultiplier',
		type : 'int'
	},{
		name : 'annualMinimumWageMultiplier',
		type : 'int'
	}, {
		name : 'creditAmount',
		type : 'float'
	}, {
		name : 'creditGarnishmentTypeId',
		type : 'int'
	}, {
		name : 'creditGarnishmentType',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'createDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'employeeGanishmentDescription',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'vendorNumber',
		type : 'string'
	}, {
		name : 'vendorName',
		type : 'string'
	}, {
		name : 'vendorAddress',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'vendorState',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
	}, {
		name : 'outstandingCredit',
		type : 'string'
	}, {
		name : 'fipsCode',
		type : 'string'
	}]
});