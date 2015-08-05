/**
 * This is contract union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'setup-contractunionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	layout : 'anchor',
	defaults : {
		xtype : 'customtextfield',
		labelWidth : 150,
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idunioncontract',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */

	{
		xtype : 'fieldcontainer',
		layout : 'column',
		defaults : {
			maxWidth : 400
		},
		items : [ {
			columnWidth : .5,
			xtype : 'container',
			maxWidth : 300,
			defaults : {
				labelWidth : 100,
				maxWidth : 300
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'combo',
				fieldLabel : 'Union Local',
				/*
				 * bind : { store : '{unionLocalsList}' },
				 */
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				name : 'unionLocal'
			} ]
		}, {
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 200,
				maxWidth : 400,
				anchor : '100%'
			},
			items : [ {
				xtype : 'combo',
				fieldLabel : 'Contract Name',
				listConfig : {
					minWidth : 300
				},
				bind : {
					store : '{contractList}'
				},
				valueField : 'id',
				displayField : 'contractName',
				queryMode : 'local',
				name : 'idContract'
			}, {
				xtype : 'combo',
				fieldLabel : 'For copy Only,union to copy to:',
				/*
				 * bind : { store : '{contractsList}' },
				 */
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				name : 'unionToCopyTo'
			} ]
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	}

	]
});