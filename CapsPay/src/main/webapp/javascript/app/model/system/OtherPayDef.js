/**
 * This is Other Pay Def model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.OtherPayDef', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'otherPayCode'
			},
			{
				name : 'description'
			},
			{
				name : 'amPayCode'
			},
			{
				name : 'scaleRate'
			},
			{
				name : 'affectsOtRate'
			},
			{
				name : 'payUsingOccScaleRate'
			},
			{
				name : 'suplPay'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			/* Expense Scale Rate Details */
			{
				name : 'idcontract'
			}, {
				name : 'contractScaleRate'
			}, {
				name : 'contractAffectsOtRate'
			} ]
});