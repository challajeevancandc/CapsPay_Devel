/**
 * setup cost group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroupDetail', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'tk1'
			},
			{
				name : 'description'
			},

			{
				name : 'tk2'
			},
			{
				name : 'tk3'
			},
			{
				name : 'tk4'
			},
			{
				name : 'tk5'
			},
			{
				name : 'category'
			},
			{
				name : 'acctType'
			},
			{
				name : 'idCostGroupDetail'
			},
			{
				name : 'idCatType'
			},

			{
				name : 'overheadType'
			},
			{
				name : 'idCostGroup'
			},
			{
				name : 'idOverheadType'
			},
			{
				name : 'tk5'
			},

			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'deleted'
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