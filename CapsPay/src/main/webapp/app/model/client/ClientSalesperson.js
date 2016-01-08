/**
 * Client - Client Salesperson model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientSalesperson', {
	extend : 'Ext.data.Model',
	idProperty : 'clientSalespersonId',
	fields : [
			{
				name : 'clientSalespersonId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'salespersonId',
				type : 'int'
			},
			{
				name : 'salespersonCode',
				type : 'string'
			},
			{
				name : 'salespersonName',
				type : 'string'
			},
			{
				name : 'rateYear1',
				type : 'float'
			},
			{
				name : 'rateYear2',
				type : 'float'
			},
			{
				name : 'rateYear3',
				type : 'float'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			} ]
});