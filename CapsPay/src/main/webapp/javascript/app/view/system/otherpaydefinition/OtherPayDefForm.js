/**
 * This is OtherPayDefinition form
 * @author svangara
 */

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefForm',{
	extend : 'CapsPay.view.common.CommonForm',
	requires : [ 'CapsPay.view.common.CommonForm',
			'CapsPay.view.common.CommonCombo' ],
	xtype : 'otherpaydefform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'textfield',
		layout : 'anchor',
		labelWidth : 150
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
	//        labelStyle: 'font-weight:bold'
	},
	items : [ {
		fieldLabel : 'Idother Pay Definition',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'IdotherPayDefinition'
	}, {
		fieldLabel : 'Other Pay Code',
		anchor : '50%',
		maxLength : 45,
		name : 'OtherPayCode'
	}, {
		xtype : 'textarea',
		fieldLabel : 'Description',
		anchor : '60%',
		name : 'Description'
	}, {
		fieldLabel : 'Am Pay Code',
		anchor : '25%',
		maxLength : 40,
		name : 'AmPayCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Scale Rate',
		anchor : '30%',
		hideTrigger : true,
		maxLength : 9,
		name : 'ScaleRate'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects Ot Rate',
		//	    	   anchor:'40%',
		name : 'AffectsOtRate'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Pay x Daily Rate',
		//	    	   anchor:'40%',
		name : 'PayUsingOccScaleRate'
	},

	{
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'checkbox',
			labelWidth : 150,
			fieldLabel : 'Is Supplemental Pay',
			//	    	   				anchor:'40%',
			name : 'SuplPay'
		}, {
			xtype : 'label',
			text : 'Contract Scale Rate',
			anchor : '10%',
			margin : '0 0 0 250px',
		}, {
			xtype : 'label',
			text : 'Affects Ot Rule',
			margin : '0 0 0 70px',
		},

		]
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'Contract',
			valueField : 'id',
			displayField : 'contractName',
			//	    	  			reference : 'gridComboItemId',
			width : '50%',
			labelWidth : 150,
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{contractList}'
			}
		}, {
			xtype : 'numberfield',
			anchor : '10%',
			padding : '0 0 0 40px',
			hideTrigger : true,
			maxLength : 9,
			name : 'ContractScaleRate'
		}, {
			xtype : 'checkbox',
			margin : '0 0 0 20px',
			name : 'AffectsOtRate1'
		},

		]
	}, ]
});