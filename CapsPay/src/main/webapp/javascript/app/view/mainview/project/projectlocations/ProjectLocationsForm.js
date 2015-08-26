/**
 * This is ProjectLocations
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'project-projectlocationsform',
	isAddAllLocationsBtn : true,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 150
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Idproject Location',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Loc Code',
		anchor : '40%',
		maxLength : 15,
//		bind : {
//			store : '{locationComboList}'
//		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'id',
		displayField : 'locName',
		queryMode : 'local',
		forceSelection : true,
		allowBlank:false,
		reference : 'locCodeCmb',
		name : 'idlocation',
		listeners : {
			select : 'onLocationCodeSelect'
		}
	}, {
		fieldLabel : 'Loc Name',
		anchor : '60%',
		maxLength : 45,
		reference : 'locNameCmb',
		editable:false,
		name : 'locName'
	}, {
		fieldLabel : 'Address1',
		anchor : '60%',
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		anchor : '40%',
		maxLength : 20,
		name : 'city'
	}, {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'State',
			bind : {
				store : '{stateList}'
			},
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			// name : 'state',
			labelWidth : 150,
			reference : 'stateCmb',
			width : '40%',
			name : 'locState',
			allowBlank : false
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			width : '25%',
			reference : 'zipCmb',
			padding : '0 0 0 15px',
			labelWidth : 30,
			maxLength : 8,
			minLength : 5,
			name : 'zip',
			allowBlank : false
		} ]
	}, {
		xtype : 'combo',
		fieldLabel : 'Country',
		reference : 'countryCmb',
		allowBlank : false,
		forceSelection : true,
		bind : {
			store : '{countryList}'
		},
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		anchor : '40%',
		name : 'country'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Geocode',
		anchor : '50%',
		reference : 'geoCodeCmb',
		name : 'geocode'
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
	} ]
});