/**
 * setup cost group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroupDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'costGroupOverheadTypeId',
	fields : [
			{
				name : 'costGroupOverheadTypeId',
				type : 'int'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'tk1',
				type : 'string'
			},
			{
				name : 'tk2',
				type : 'string'
			},
			{
				name : 'tk3',
				type : 'string'
			},
			{
				name : 'tk4',
				type : 'string'
			},
			{
				name : 'tk5',
				type : 'string'
			},
			
			{
				name : 'category',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
			},
			{
				name : 'costGroupDetailId',
				type : 'int'
			},
			{
				name : 'categoryTypeId',
				type : 'int'
			},

			{
				name : 'overheadType',
				type : 'string'
			},
			{
				name : 'costGroupId',
				type : 'int'
			},
			{
				name : 'overheadTypeId',
				type : 'int'
			},
			{
				name : 'costCode',
				type : 'string'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});