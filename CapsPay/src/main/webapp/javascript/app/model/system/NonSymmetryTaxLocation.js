/**
 * System's Non-Symmetry Tax Location model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymmetryTaxLocation', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idtaxNonSymmetry',
				type : 'int'
			},
			{
				name : 'idlocation',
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
				name : 'LocationLvl',
				type : 'int'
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
			} ]

});