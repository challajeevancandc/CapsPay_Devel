/**
 * Main's eor - Eor Employee -> I9 view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeI9', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-i9',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeei9Grid',
	formReference : 'eoremployeei9Form',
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
		reference : 'eorEmployeeI9Form',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		items : [
				{
					xtype : 'label',
					html : 'Select one document from List A'
				},
				{
					xtype : 'label',
//					margin : '10 0 10 0',
					html : '<br>List A - Documents that Establish Both Identity and Employment Eligibility'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'List A Document',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					listConfig : {
						minWidth : 300
					},
//					bind : {
//						store : '{targetedBatchList}'
//					},
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'box',
					hidden : false,
					autoEl : {
						tag : 'hr'
					}
				}, 
				{
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						pack:'center'
					},
					items : [ {
						xtype : 'label',
						labelStyle : 'font-weight:bold;',
						text : 'OR'
					} ]
				},
				{
					xtype : 'label',
					html : "Select one document from List B AND one from List C <br>List B - Document that Establish Identity"
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'List B Document',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					listConfig : {
						minWidth : 300
					},
//					bind : {
//						store : '{targetedBatchList}'
//					},
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'label',
					html : "<br>List C - Document that Establish Employment Eligibility"
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'List C Document',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					listConfig : {
						minWidth : 300
					},
//					bind : {
//						store : '{targetedBatchList}'
//					},
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					name : ''
				},
				{
					xtype : 'container',
					layout : 'hbox',
					padding : '5 5 0 0',
					// anchor : '80%',
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Updated Userid',
						name : 'updateUser'
					}, {
						xtype : 'tbspacer',
						width : 90
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						name : 'updateDatetime'
					} ]
				}
				]
		}

		]

});