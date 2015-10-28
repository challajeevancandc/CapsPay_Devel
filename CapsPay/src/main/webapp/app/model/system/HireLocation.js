/**
 * System's hire loaction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.system.HireLocation', {
	extend : 'Ext.data.Model',
	idProperty : 'hireLocationId',
	fields : [
			{
				name : 'hireLocationId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'hireLocationCode',
				type : 'string'
			},
			{
				name : 'hireLocationName',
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});