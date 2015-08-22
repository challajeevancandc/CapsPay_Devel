/**
 * setup contracts model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractWorkLocation', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'locCode',
				type : 'string'
			},
			{
				name : 'locName',
				type : 'string'
			},
			{
				name : 'idLocation',
				type : 'int'
			},
			{
				name : 'idContract',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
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
			}, ]

});