/**
 * System's Non-Symmetry Tax model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymmetryTaxClient', {
	extend : 'Ext.data.Model',
	idProperty : 'nonSymmetryTaxClientId',
	fields : [
			{
				name : 'nonSymmetryTaxClientId',
				type : 'int'
			},
			{
				name : 'nonSymmetryTaxId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
	]

});