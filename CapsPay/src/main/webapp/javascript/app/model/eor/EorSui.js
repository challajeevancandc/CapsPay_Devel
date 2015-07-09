/**
 * Eor Sui model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.EorSui', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'ideor'
			},
			{
				name : 'state'
			},
			{
				name : 'year'
			},
			{
				name : 'rate'
			},
			{
				name : 'includeOtherStateSuiWagesInYtd'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'importDatetime'
			},
			{
				name : 'importFileName'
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
			}, {
				name : 'updateUser'
			} ]
});