/**
 * Admin's setup - Over Head Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.OverHeadType', {
	extend : 'Ext.data.Model',
	idProperty : 'overheadTypeId',
	fields : [
			{
				name : 'overheadTypeId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'overheadType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'deleted',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'overheadTypeDesc',
				type : 'string',
				convert : function(v, record) {
					return record.get('overheadType') + ' - ' + record.get('description');
				}
			} ]

});