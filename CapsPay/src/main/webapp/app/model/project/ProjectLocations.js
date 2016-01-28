/**
 * project - ProjectLocations model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectLocations', {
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
				name : 'address1',
			    type : 'string'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'geocode',
				type : 'string'
			},
			{
				name : 'municipalityCode',
				type : 'string'
			},
			{
				name : 'schoolDistrictCode',
				type : 'string'
			},
			{
				name : 'transitDistrictCode',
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
			},
			{
				name : 'batchUse',
				type : 'string'
			}]

});