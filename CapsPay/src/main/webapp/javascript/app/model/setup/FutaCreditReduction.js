/**
 * Admin's setup - Futa Credit Reduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FutaCreditReduction', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'state'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'year'
			},
			{
				name : 'rate'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'deleted'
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