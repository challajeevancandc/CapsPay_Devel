/**
 * Reports - Upload Report Model
 * 
 * @author Khusab
 */

Ext.define('CapsPay.model.reports.UploadReport', {
	extend: 'Ext.data.Model',
	idProperty: 'uploadReportsId',
	fields: [{
		name: 'uploadReportsId',
		defaultValue: 0,
		type: 'int'
	}, {
		name: 'reportId',
		type: 'int'
	}, {
		name: 'reportName',
		type: 'string'
	}, {
		name: 'isUploadToFMS',
		type: 'int'
	}, {
		name: 'reportOrder',
		type: 'int'
	}, {
		name: 'deleted',
		type: 'int'
	}, {
		name: 'updateDatetime',
		type: 'date',
		convert: function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name: 'userId',
		type: 'int'
	},{
		name: 'updateUser',
		type: 'int'
	},{
		name: 'createdOn',
		type: 'date'
	},{
		name: 'createdBy',
		type: 'int'
	}]
});