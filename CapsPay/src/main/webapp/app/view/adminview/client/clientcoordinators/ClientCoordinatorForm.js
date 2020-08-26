/**
 * Client - Client Coordinator form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'client-clientcoordinatorform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 120,
		anchor : '100%',
		labelSeparator : ''
	},
	defaults : {
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Coordinator Id',
		hidden : true,
		name : 'clientCoordinatorId'
	},
	// {
	// xtype : 'customtextfield',
	// fieldLabel : 'UpdateCount',
	// hidden : true,
	// name : 'updateCount'
	// },
	/* eof the hidden field */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Client Coordinator',
		bind : {
			store : '{clientCoordinatorComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		reference : 'clientCoordinatorCmb',
		valueField : 'securityUserId',
		displayField : 'lastName',
		queryMode : 'local',
		name : 'securityUserId'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Coordinator Type',
		hidden : false,
		bind : {
			store : '{coordinatorTypeList}'
		},
		maxWidth : 400,
		allowBlank : false,
		forceSelection : true,
		valueField : 'coordinatorType',
		displayField : 'coordinatorTypeDescription',
		queryMode : 'local',
		value : 'M',
		reference : 'coordinatorTypeCmb',
		name : 'coordinatorType'
	}, {
		xtype : 'radiogroup',
		fieldLabel: 'Coordinator Office',
		columns: 2,
		maxWidth : 250,
		vertical: true,
		items: [{
	    	 boxLabel: 'LA',
	    	 checked : true,
	    	 name: 'coordinatorOffice',
	    	 inputValue: 'LA'
	    }, {
	    	boxLabel: 'NY',
	    	name: 'coordinatorOffice',
	    	inputValue: 'NY'
	    }]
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
	}]
});