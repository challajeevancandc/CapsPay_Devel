/**
 * project - ProjectLocation Combo model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectLocationCombo', {
	extend : 'Ext.data.Model',
	idProperty : 'projectLocationId',
	fields : [
			{
				name : 'projectLocationId',
				type : 'int'
			},
			{
				name : 'locationId',
				type : 'int'		
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'locationCode',
				type : 'string'
			},
			{
				name : 'locationName',
			    type : 'string'
			},
			{
				name : 'locationState',
				type : 'string'
			},
			{
				name : 'locationLocalTaxCode',
			    type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'geocode',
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
				name : 'locationNameZip',
				type : 'string',
				convert : function(v, record) {
					return record.get('locationCode') + ' - '+ record.get('zip');
				}
			}]
});