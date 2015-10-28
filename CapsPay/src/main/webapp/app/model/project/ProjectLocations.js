/**
 * project - ProjectLocations model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectLocations', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idlocation'
			},
			{
				name : 'idproject'
			},
			{
				name : 'locCode'
			},
			{
				name : 'locName'
			},
			{
				name : 'address1'
			},
			{
				name : 'city'
			},
			{
				name : 'state'
			},
			{
				name : 'zip'
			},
			{
				name : 'country'
			},
			{
				name : 'geocode'
			},
			{
				name : 'municipalityCode'
			},
			{
				name : 'schoolDistrictCode'
			},
			{
				name : 'transitDistrictCode'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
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