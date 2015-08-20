/**
 * setup cost group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroupDetail', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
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
				name : 'tk6',
				type : 'string'
			},
			{
				name : 'tk7',
				type : 'string'
			},
			{
				name : 'tk8',
				type : 'string'
			},
			{
				name : 'tk9',
				type : 'string'
			},
			{
				name : 'tk10',
				type : 'string'
			},
			{
				name : 'category',
				type : 'string'
			},
			{
				name : 'acctType',
				type : 'string'
			},
			{
				name : 'idCostGroupDetail',
				type : 'int'
			},
			{
				name : 'idCatType',
				type : 'int'
			},

			{
				name : 'overheadType',
				type : 'string'
			},
			{
				name : 'idCostGroup',
				type : 'int'
			},
			{
				name : 'idOverheadType',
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
			} ]

});