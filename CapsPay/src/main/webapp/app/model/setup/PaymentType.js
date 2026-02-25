/**
 * Admin's setup - Payment Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.PaymentType', {
	extend : 'Ext.data.Model',
	idProperty : 'paymentTypeId',
	fields : [{
		name : 'paymentTypeId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'paymentType',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'scale',
		type : 'float'
	}, {
		name : 'sortOrder',
		type : 'int'
	}, {
		name : 'status',
		type : 'string'
	}, {
		name : 'expenseMask',
		type : 'string'
	}, {
		name : 'expenseMaskCorp',
		type : 'string'
	}, {
		name : 'revenueMask',
		type : 'string'
	}, {
		name : 'revenueMaskCorp',
		type : 'string'
	}, {
		name : 'isVacation',
		type : 'int'
	}, {
		name : 'isUsage',
		type : 'int'
	}, {
		name : 'isTaxable',
		type : 'int'
	}, {
		name : 'isSession',
		type : 'int'
	}, {
		name : 'isMultiple',
		type : 'int'
	}, {
		name : 'isMisc',
		type : 'int'
	}, {
		name : 'isHoliday',
		type : 'int'
	}, {
		name : 'isFringeable',
		type : 'int'
	}, {
		name : 'isFeesable',
		type : 'int'
	}, {
		name : 'isExpense',
		type : 'int'
	}, {
		name : 'isCompable',
		type : 'int'
	}, {
		name : 'isCommissionable',
		type : 'int'
	}, {
		name : 'isRegularPay',
		type : 'int'
	}, {
		name : 'isOvertimePay',
		type : 'int'
	}, {
		name : 'isSupplementalPay',
		type : 'int'
	}, {
		name : 'isArtist',
		type : 'int'
	}, {
		name : 'isShowHours',
		type : 'int'
	}, {
		name : 'isShowLocation',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'isWorkedHours',
		type : 'int'
	}, {
		name : 'isFicaAndMedExempt',
		type : 'int'
	},{
		name : 'isNondiscretionary',
		type : 'int'
	}, {
		name : 'isMealPenalty',
		type : 'int'
	},{
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},{
		name : 'isSickPay',
		type : 'int'
	},{
		name : 'isDailyPay',
        type : 'int'
	},{
		name : 'isExcludeFromVacationAccruals',
        type : 'int'
	},{
		name : 'isAutoDeductionDefault',
		type : 'int'
	},{
		name : 'isApplyAutoDeduction',
		type : 'int'
	},{
		name : 'deductionTypeId',
		type : 'int'
	},{
		name : 'isVacationAccrualTaken',
		type : 'int'
	}]
});