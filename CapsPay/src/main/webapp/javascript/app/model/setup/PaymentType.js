/**
 * Admin's setup - Payment Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.PaymentType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'payType'
			},
			{
				name : 'description'
			},
			{
				name : 'scale'
			},
			{
				name : 'sortOrder'
			},
			{
				name : 'status'
			},
			{
				name : 'expMask'
			},
			{
				name : 'expMaskCorp'
			},
			{
				name : 'revMask'
			},
			{
				name : 'revMaskCorp'
			},
			{
				name : 'isVacation'
			},
			{
				name : 'isUsage'
			},
			{
				name : 'isTaxable'
			},
			{
				name : 'isSession'
			},
			{
				name : 'isMultiple'
			},
			{
				name : 'isMisc'
			},
			{
				name : 'isHoliday'
			},
			{
				name : 'isFringeable'
			},
			{
				name : 'isFeesable'
			},
			{
				name : 'isExpense'
			},
			{
				name : 'isCompable'
			},
			{
				name : 'isCommissionable'
			},
			{
				name : 'isRegularPay'
			},
			{
				name : 'isOvertimePay'
			},
			{
				name : 'isSupplementalPay'
			},
			{
				name : 'isArtist'
			},
			{
				name : 'isShowHours'
			},
			{
				name : 'isShowLocation'
			},
			{
				name : 'isSickTimeAccrual'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'createDatetime'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});