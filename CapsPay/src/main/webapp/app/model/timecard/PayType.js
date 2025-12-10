/**
 * Timecard - PayType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.PayType', {
	extend : 'Ext.data.Model',
	idProperty : 'payTypeId',
	fields : [{
		name : 'payTypeId',
		type : 'int'
	}, {
		name : 'payType',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'sortOrder',
		type : 'string'
	}, {
		name : 'isMultiple',
		type : 'int'
	}, {
		name : 'isUsage',
		type : 'int'
	}, {
		name : 'isSession',
		type : 'int'
	}, {
		name : 'scale',
		type : 'float'
	}, {
		name : 'isVacation',
		type : 'int'
	}, {
		name : 'isHoliday',
		type : 'int'
	}, {
		name : 'isMisc',
		type : 'int'
	}, {
		name : 'isExpense',
		type : 'int'
	}, {
		name : 'isTaxable',
		type : 'int'
	}, {
		name : 'isCompable',
		type : 'int'
	}, {
		name : 'isFringeable',
		type : 'int'
	}, {
		name : 'isCommissionable',
		type : 'int'
	}, {
		name : 'isFeesable',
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
		name : 'status',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'string'
	}, {
		name : 'updateUser',
		type : 'string'
	}, {
		name : 'updateUserid',
		type : 'string'
	}, {
		name : 'isShowLocation',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'isMealPenalty',
		type : 'int'
	}, {
		name : 'isDailyPay',
		type : 'int'
	}]
});