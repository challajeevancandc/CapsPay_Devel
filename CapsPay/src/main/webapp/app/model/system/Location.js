/**
 * System's loaction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.system.Location', {
	extend : 'Ext.data.Model',
	idProperty : 'locationId',
	fields : [
			{
				name : 'locationId',
				defaultValue : 0,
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
				name : 'isHideOnExternal',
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