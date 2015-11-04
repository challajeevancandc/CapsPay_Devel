/**
 * Reports - Report Group detail form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetailForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'reports-reportgroupdetailform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	defaults : {
		labelWidth : 140,
		anchor : '100%',
		maxWidth : 700,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Report Group Detail Id',
		hidden : true,
		name : 'reportGroupDetailId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Report',
		forceSelection : true,
		allowBlank : false,
		maxWidth : 400,
		valueField : 'reportId',
		displayField : 'reportName',
		queryMode : 'local',
		bind : {
			store : '{reportList}'
		},
		reference : 'reportCmb',
		name : 'reportId'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Break on Cost Code',
		maxWidth : 150,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isBreakOnCostCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Report Order',
		allowBlank : false,
		maxWidth : 180,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		maxLength : 2,
		allowDecimals : false,
		name : 'reportOrder'
	},

	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		fieldLabel : 'Number of copies',
		cls : 'fieldContainerCls',
		width : '100%',
		defaults : {
			xtype : 'numberfield',
			labelAlign : 'top',
			labelSeparator : '',
			minValue : 0, // prevents negative numbers
			value : 0,
			// Remove spinner buttons, and arrow key and mouse wheel listeners
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			maxLength : 2,
			/*allowBlank : false,*/
			allowDecimals : false,
			maxWidth : 35,
			width : '30%'
		},
		items : [ {
			fieldLabel : 'Batch',
			name : 'batchCopies'
		}, {
			fieldLabel : 'Edit',
			margin : '0 0 0 20',
			name : 'editCopies'
		}, {
			fieldLabel : 'Invoice',
			margin : '0 0 0 20',
			name : 'invoiceCopies'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defaults:{
			labelSeparator : ''
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 140,
			fieldLabel : 'Last updated By'
		},{
			xtype : 'displayfield',
			name : 'updateUser'
		},  {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	} ]

});