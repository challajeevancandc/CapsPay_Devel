/**
 * This is contract union form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunions.ContractUnionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'contractunionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'idunioncontract',
		anchor : '30%',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'IsDeleted',
		hidden : true,
		labelWidth : 180,
		name : 'deleted',
		anchor : '70%'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */

	{
		xtype : 'fieldcontainer',
		anchor : '70%',
		layout : 'column',
		items : [ {
			columnWidth : .5,
			xtype : 'container',
			defaults : {
				labelWidth : 100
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
		// anchor : '80%',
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