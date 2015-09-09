/**
 * setup-contract work location form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-contractworklocationform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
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
		fieldLabel : 'ContractId',
		hidden : true,
		reference : 'relatedContractId',
		name : 'contractId',
		allowblank : false
	},
	/* end of hidden */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Work Loc Name',
		allowBlank : false,
		name : 'locationId',
		reference : 'workLocationName',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'id',//<------------------
		displayField : 'locationName',
		queryMode : 'local',
		listeners : {
			select : 'onWorkLocationNameSelect'
		}
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Work Loc Code',
		allowBlank : false,
		editable : false,
		name : 'locCode1',
		reference : 'locCode'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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
		} ]
	}

	]
});