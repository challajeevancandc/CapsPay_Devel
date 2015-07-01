/**
 * Admin's setup - Payment Type model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.PaymentType', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'paymentType'
	}, {
		name : 'description'
	}, {
		name : 'multiplier'
	}, {
		name : 'sortOrder'
	}, {
		name : 'status'
	}, {
		name : 'expenseMask'
	}, {
		name : 'expenseMaskCorporation'
	}, {
		name : 'revenueMask'
	}, {
		name : 'revenueMaskCorporation'
	}, {
		name : 'isVacationPay'
	}, {
		name : 'isUsage'
	}, {
		name : 'isTaxable'
	}, {
		name : 'isSession'
	}, {
		name : 'isMultiple'
	}, {
		name : 'isMisc'
	}, {
		name : 'isHolidayPay'
	}, {
		name : 'isFringeablePay'
	}, {
		name : 'isFeesable'
	}, {
		name : 'isCompable'
	}, {
		name : 'isCommissionable'
	}, {
		name : 'isRegularPay'
	}, {
		name : 'isOvertimePay'
	}, {
		name : 'isArtist'
	}, {
		name : 'showHours'
	}, {
		name : 'showLocation'
	}, {
		name : 'sicktimeAccrual'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    } ]

});