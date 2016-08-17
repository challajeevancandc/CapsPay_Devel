/**
 * setup-contract work location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-contractworklocationform',
	isAddAllLocationsBtn : true,
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		anchor : '100%',
		maxWidth : 400
	},

	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'ContractWork Locaion Id',
		hidden : true,
		name : 'contractWorkLocationId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end of hidden */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Work Loc Name',
		allowBlank : false,
		reference : 'workLocationName',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'locationId',
		displayField : 'locationName',
		queryMode : 'local',
		name : 'locationId',
		listeners : {
			select : 'onWorkLocationNameSelect'
		}
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Work Loc Code',
		/* allowBlank : false, */
		editable : false,
		name : 'locationCode',
		reference : 'txtLocationCode'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}
	]
});