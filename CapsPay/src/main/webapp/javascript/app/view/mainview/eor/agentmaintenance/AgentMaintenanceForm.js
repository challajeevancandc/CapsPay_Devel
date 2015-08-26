/**
 * Main -> EOR - Agent Maintenance detail view form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'mainview.eor.agentmaintenanceform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	layout : 'anchor',
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		// maxWidth : 600,
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'IdAgent',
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
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		defaults : {
			maxWidth : 300,
			width : '50%'
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Agent Number',
			maxLength : 20,
			maxWidth : 250,
			allowBlank : false,
			name : 'agentNumber'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Active',
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 50,
			margin : '0 0 0 10',
			name : 'isActive'
		} ]
	}, {
		fieldLabel : 'Agent Name',
		maxLength : 40,
		maxWidth : 500,
		allowBlank : false,
		name : 'agentName'
	}, {
		fieldLabel : 'Address 1',
		maxLength : 40,
		maxWidth : 500,
		allowBlank : false,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		maxLength : 20,
		maxWidth : 300,
		allowBlank : false,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		defaults : {
			maxWidth : 300,
			width : '50%'
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			bind : {
				store : '{stateList}'
			},
			listConfig : {
				minWidth : 300
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			allowBlank : false,
			name : 'state'
		}, {
			xtype : 'numberfield',
			maxWidth : 200,
			labelWidth : 50,
			allowBlank : false,
			margin : '0 0 0 10',
			minValue : 0, // prevents negative numbers
			// Remove spinner buttons, and arrow key and mouse wheel
			// listeners
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			fieldLabel : 'Zip',
			maxLength : 10,
			name : 'zip'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Country',
		allowBlank : false,
		maxWidth : 300,
		value :Helper.getDefaultCountry(),
		// forceSelection : true,
		bind : {
			store : '{countryList}'
		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		name : 'country'
	}, {

		fieldLabel : 'Email',
		maxLength : 90,
		maxWidth : 500,
		vtype : 'email',
		name : 'email'
	}, {

		fieldLabel : 'Phone 1',
		maxLength : 20,
		maxWidth : 300,
		name : 'phone1'
	}, {
		fieldLabel : 'Phone 2',
		maxLength : 20,
		maxWidth : 300,
		name : 'phone2'
	}, {
		fieldLabel : 'Fax',
		maxLength : 20,
		maxWidth : 300,
		name : 'fax'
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