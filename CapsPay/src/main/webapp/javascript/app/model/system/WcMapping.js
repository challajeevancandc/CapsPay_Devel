/**
 * This is Wc Mapping model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcMapping', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idaxWorkCompDef',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'amWcompCode',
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
				name : 'updateUser',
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
			}

	]
});