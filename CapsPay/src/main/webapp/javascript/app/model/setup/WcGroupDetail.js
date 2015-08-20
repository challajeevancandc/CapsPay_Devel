/**
 * setup - w/c group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroupDetail', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'IdWcCode',
				type : 'int'
			},
			{
				name : 'IdWcGroup',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'wcCode',
				type : 'string'
			},
			{
				name : 'basedOnHours',
				type : 'int'
			},
			{
				name : 'excludeCorps',
				type : 'int'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'limit',
				type : 'float'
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
				name : 'IdWcState',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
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