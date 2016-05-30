/**
 * Main's reports - Submit reports view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReport',
	{
		extend : 'Ext.form.Panel',
		requires : [
				'CapsPay.view.mainview.reports.submitreports.SubmitReportModel',
				'CapsPay.view.mainview.reports.submitreports.SubmitReportController' ],
		xtype : 'main-reports-submitreport',
		autoScroll : true,
		layout : 'anchor',
		title : 'Submit Reports',
		reference : 'formSubmitReport',
		controller : 'main-reports-submitreport-viewctrl',
		viewModel : {
			type : 'main-reports-submitreport-viewmodel'
		},
		bodyPadding : 10,
		fieldDefaults : {
			labelSeparator : ''
		},
		items : [
				{
					xtype : 'label',
					anchor : '100%',
					text : 'Select a Report Name,fill in the parameters,then click submit'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					margin : '20 0 20 0',
					fieldLabel : 'Report Name',
					valueField : 'reportId',
					displayField : 'reportName',
					queryMode : 'local',
					maxWidth : 400,
					anchor : '100%',
					forceSelection : true,
					bind : {
						store : '{submitReportComboList}'
					},
					reference : 'cmbReportList',
					listeners:{
						select : 'onReportComboSelect'
					},
					name : 'reportId'
				},
				{
					xtype : 'fieldset',
					maxWidth : 700,
					title : 'Report Parameters',
					anchor : '100%',
					autoHeight : true,
					autoDestroy : true ,
					reference : 'fieldSetReportParameters',
					items : [ {
						xtype : 'form',
						border : false,
						bodyStyle: 'background:#F6F6F6;',
						style : 'background:#F6F6F6;',
						reference : 'submitReportForm'
					} ] 

				} ]
	});