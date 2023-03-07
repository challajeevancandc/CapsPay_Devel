/**
 * Reports - Upload Report form view .
 * 
 * @author Khusab
 */

Ext.define('CapsPay.view.adminview.reports.uploadreport.UploadReportForm', {
	extend: 'CapsPay.view.common.CustomForm',
	requires: ['CapsPay.view.common.CustomForm'],
	xtype: 'reports-uploadreportform',
	bodyPadding: '5 10 5 10',
	autoScroll: true,
	layout: {
		type: 'anchor'
	},
	defaults: {
		labelWidth: 140,
		anchor: '100%',
		maxWidth: 1200,
		labelSeparator: ''
	},
	items: [
		{
			xtype: 'customtextfield',
			fieldLabel: 'Upload Reports Id',
			hidden: true,
			name: 'uploadReportsId'
		},
		{
			xtype: 'fieldcontainer',
			layout: 'hbox',
			cls: 'fieldContainerCls',
			//width: '100%',

			items: [{
				xtype: 'combo',
				selectOnFocus: true,
				fieldLabel: 'Report',
				allowBlank: false,
				maxWidth: 400,
				width: '100%',
				valueField: 'reportId',
				displayField: 'reportName',
				queryMode: 'local',
				bind: {
					store: '{reportList}'
				},
				reference: 'reportCmb',
				name: 'reportId'
			}, {
				xtype: 'checkbox',
				fieldLabel: 'Upload To FMS',
				labelWidth: 100,
				labelAlign: 'right',
				allowBlank: false,
				vertical: true,
				maxWidth: 250,
				inputValue : 1,
				uncheckedValue : 0,
				width: '30%',
				margin: '0 0 0 0',
				name:'isUploadToFMS',
				reference: 'isUploadToFMS',
				items: [
					{ boxLabel: 'Yes', name: 'isUploadToFMS', inputValue: 1 },
					{ boxLabel: 'No', name: 'isUploadToFMS', inputValue: 0 }
				]
			}]

		},{
			xtype: 'container',
			layout: 'hbox',
			padding: '5 5 0 0',
			defaults: {
				labelSeparator: ''
			},
			items: [{
				xtype: 'displayfield',
				labelWidth: 140,
				fieldLabel: 'Last updated By'
			}, {
				xtype: 'displayfield',
				name: 'userId'
			}, {
				xtype: 'displayfield',
				labelSeparator: '',
				margin: '0 0 0 10',
				labelWidth: 15,
				fieldLabel: ' @ '
			}, {
				xtype: 'displayfield',
				margin: '0 0 0 10',
				name: 'updateDatetime'
			}]
		}]

});