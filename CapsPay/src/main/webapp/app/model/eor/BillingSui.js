/**
 * Billing Sui model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.BillingSui', {
	extend : 'Ext.data.Model',
	idProperty : 'billingSuiId',
	fields : [
			{
				name : 'billingSuiId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'year',
				type : 'int'
			},
			{
				name : 'includeOtherStateSuiWagesInYtd',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'importDateTime',
				type : 'date'
			},
			{
				name : 'importFileName',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			} ]
});