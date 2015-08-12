/**
 * Main's eor - Eor Employee -> Deductions view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-corporation',
	// added property to get the grid object and form
	// dynamically
	gridReference : 'eoremployeecorporationGrid',
	formReference : 'eoremployeecorporationForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeCorporationForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Federal TIN/EIN',
			margin : '5 0 0 5',
			anchor : '30%',
			maxWidth : 300,
			name : 'fin'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Name',
			margin : '5 0 0 5',
			anchor : '40%',
			maxWidth : 400,
			name : 'corporateName'
		},{
			xtype : 'combo',
			fieldLabel : 'Active',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			anchor : '20%',
			maxWidth : 200,
			margin : '5 0 0 5',
			bind : {
//				store : '{stateList}'
			},
//			listConfig : {
//				minWidth : 200
//			},
			name : 'state'
		}, {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			items : [ {
				xtype : 'fieldcontainer',
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				defaults : {
					labelWidth : 120,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Address1',
					margin : '5 0 0 5',
					anchor : '40%',
					maxWidth : 400,
					name : 'address1'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'City',
					margin : '5 0 0 5',
					anchor : '40%',
					maxWidth : 400,
					name : 'city'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Zip',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					margin : '5 0 0 5',
					anchor : '40%',
					maxWidth : 400,
					name : 'zip'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update UserId',
					margin : '5 0 0 5',
					anchor : '40%',
					maxWidth : 400,
					name : 'updateUser'
				} ]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'vbox',
					pack : 'start'
				},
				defaults : {
					labelWidth : 100,
					labelSeparator : ''
				},
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Address2',
					margin : '5 0 0 10',
					anchor : '40%',
					maxWidth : 400,
					name : 'address2'
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'hbox',
						pack : 'start'
					},
					defaults : {
						labelSeparator : ''
					},
					items : [ {
						xtype : 'combo',
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'name',
						queryMode : 'local',
						forceSelection : true,
						anchor : '20%',
						maxWidth : 200,
						margin : '5 0 0 10',
						bind : {
							store : '{stateList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'state'
					}, {
						xtype : 'combo',
						fieldLabel : 'Country',
						labelWidth : 60,
						valueField : 'iso',
						displayField : 'name',
						value : Helper.getDefaultCountry(),
						queryMode : 'local',
						forceSelection : true,
						anchor : '30%',
						maxWidth : 300,
						margin : '5 0 0 10',
						bind : {
							store : '{countryList}'
						},
						listConfig : {
							minWidth : 200
						},
						name : 'country'
					} ]
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					anchor : '30%',
					maxWidth : 300,
					labelStyle : 'visibility:hidden',
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					anchor : '30%',
					maxWidth : 300,
					margin : '0 0 0 10',
					name : 'updateDatetime'
				} ]
			} ]
		} ]
	}

	]

});