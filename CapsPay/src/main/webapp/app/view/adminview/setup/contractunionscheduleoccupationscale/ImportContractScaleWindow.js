Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ImportContractScaleWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ImportContractScaleWindowController','CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractScaleRateImportStore'],
	controller : 'setup-contractunionscheduleoccupationscale-importcontractscalewindowcontroller-viewctrl',
	// parentViewController : null,
	xtype : 'importContractScaleWindow',
	gridReference : 'importContractScaleGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Import Contract scale rate',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
    	xtype: 'filefield',
    	fieldLabel : 'Choose file',
    	labelWidth : 90,
    	margin : '10 0 0 10',
        name: 'importFileField',
        width: '90%',
        allowBlank: false,
        regex: /(.)+((\.xls)|(\.xlsx)|(\.csv)(\w)?)$/i,
        regexText: 'Only excel files are accepted',
        buttonText: 'Choose File...',
        reference : 'importFileRef',
        listeners: {
            change: 'onFileChange'
        }
    },{
    	xtype: 'textfield',
    	fieldLabel : 'Contract Name',
    	labelWidth : 90,
    	hidden : true,
        reference : 'contractNameRef'
    },{
		xtype : 'grid',
		reference : 'importContractScaleGrid',
//		hidden : true,
		flex : 1,
		autoScroll : true,
		
		store : Ext.create('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractScaleRateImportStore'),
		
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Scale Rate Id',
			dataIndex : 'contractUnionScheduleOccupationScaleId',
			hidden : true,
			// flex : 1,
			minWidth : 150
		}, {
			text : 'Schedule Occupation Id',
			dataIndex : 'contractUnionScheduleOccupationId',
			hidden : true,
			// flex : 1,
			minWidth : 100
		}, {
			text : 'Contract Name',
			dataIndex : 'contractName',
			// flex : 1,
			minWidth : 120
		},{
			text : 'Union Id',
			dataIndex : 'unionId',
			// flex : 1,
			minWidth : 120
		},{
			text : 'Schedule Code',
			dataIndex : 'scheduleCode',
			// flex : 1,
			minWidth : 120
		},{
			text : 'Occ Code',
			dataIndex : 'occCode',
			// flex : 1,
			minWidth : 120
		},{
			text : 'Prod',
			dataIndex : 'prod',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Scale Rate',
			dataIndex : 'scaleRate',
			// flex:1,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.000000')
		}, {
			text : 'Rate Units',
			dataIndex : 'rateUnits',
			// flex:1,
			minWidth : 100
		}, {
			text : 'Distant Scale Rate',
			dataIndex : 'distantScaleRate',
			minWidth : 150,
			renderer : Ext.util.Format.numberRenderer('0.000000')
		}, {
			text : 'Hourly Scale Rate',
			dataIndex : 'hourlyScaleRate',
			// flex:1,
			hidden : true,
			minWidth : 120,
			renderer : Ext.util.Format.numberRenderer('0.000000')
		}, {
			text : 'Hourly Scale OT Rate',
			dataIndex : 'hourlyScaleOtRate',
			minWidth : 150,
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			// flex : 1,
			hidden : true
		}, /*{
			text : 'Contract Type',
			dataIndex : 'contractType',
			minWidth : 120,
			// flex : 1,
			hidden : true
		}, */{
			text : 'Scale Prod Fee',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			dataIndex : 'scaleProdFee',
			minWidth : 100
		}, {
			text : 'Scale Prod Fee Units',
			dataIndex : 'scaleProdFeeUnits',
			minWidth : 120,
			hidden : true
		}, {
			text : 'Distant Hourly Scale Rate',
			dataIndex : 'distantHourlyScaleRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			hidden : true,
			minWidth : 150
		}, {
			text : 'Distant Hourly Scale OT Rate',
			dataIndex : 'distantHourlyScaleOtRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			hidden : true,
			minWidth : 150
		}, {
			text : 'Distant Scale Prod Fee',
			dataIndex : 'distantScaleProdFee',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			hidden : true,
			minWidth : 100
		}, {
			text : 'Benefit Hourly Scale Rate',
			dataIndex : 'benefitHourlyScaleRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			hidden : true,
			minWidth : 200
		}]
	}

	],
	bbar : [ '->', {
		xtype : 'button',
		text : 'Upload',
		disabled : true,
		reference : 'uploadBtn',
		handler : 'uploadTemplateFile'
	}, {
		xtype : 'button',
		text : 'Cancel',
		handler : 'onCancelClicked'
	}]
});