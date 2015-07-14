/**
 * ChangeOfDay model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.ChangeOfDay', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'ruleName'
			},
			{
				name : 'description'
			},
			{
				name : 'isActive'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser'
			} ]
});