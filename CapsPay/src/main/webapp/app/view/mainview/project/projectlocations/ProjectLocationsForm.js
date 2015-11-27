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
	bodyPadding : '5 10 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 100
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Idproject Location',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'projectLocationId'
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
		fieldLabel : 'Location Code',
		anchor : '30%',
		bind : {
			store : '{locationComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'locationId',
		displayField : 'locationName',
		queryMode : 'local',
		forceSelection : true,
		allowBlank:false,
		reference : 'locationNameCmb',
		name : 'locationId',
		listeners : {
			select : 'onLocationCodeSelect'
		}
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Loc Name',
		anchor : '30%',
		maxLength : 45,
		editable:false,
		name : 'locationName',
		reference : 'txtLocationCode',
	}, {
		fieldLabel : 'Address1',
		anchor : '30%',
		maxLength : 40,
		name : 'address1'
	}, {
		fieldLabel : 'City',
		anchor : '30%',
		maxLength : 20,
		name : 'city',
		reference : 'txtCity',
	}, {
		xtype : 'fieldcontainer',
		anchor : '40%',
		layout : 'hbox',
		items : [ {
			xtype : 'combo',
			fieldLabel : 'State',
			bind : {
				store : '{stateComboList}'
			},
			listConfig : {
				minWidth : 200
			},
			valueField : 'state',
			displayField : 'state',
			tpl: Ext.create('Ext.XTemplate',
	                  '<tpl for=".">',
	                   '<div class="x-boundlist-item">',
	                     '{state} - {name}',
	                   '</div>',
	                  '</tpl>'
			),
			queryMode : 'local',
			reference : 'stateCmb',
			width : '49%',
			name : 'state',
			allowBlank : false
		}, 
		{
			xtype : 'customtextfield',
			fieldLabel : 'Zip',
			maxWidth : 120,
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
		anchor : '30%',
		name : 'country'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Geocode',
		anchor : '50%',
		reference : 'geoCodeCmb',
		name : 'geocode'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} ]
});