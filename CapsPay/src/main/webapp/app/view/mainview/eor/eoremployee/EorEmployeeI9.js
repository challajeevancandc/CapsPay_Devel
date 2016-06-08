/**
 * Main's eor - Eor Employee -> I9 view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeI9', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters','CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel',
	 			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeData' ],
	xtype : 'eoremployee-i9',
	// added property to get the grid object and form dynamically
//	gridReference : 'eoremployeei9Grid',
//	formReference : 'eoremployeei9Form',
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
		        	xtype : 'hiddenfield',
		        	name : 'eorEmployeeI9Id'
		         },
		         {
			        	xtype : 'hiddenfield',
			        	name : 'updateCount'
		         },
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
					valueField : 'documentId',
					displayField : 'documentDescription',
					queryMode : 'local',
//					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					reference : 'listADocumentCombo',
					listeners : {
						select : 'onComboASelect'
					},
					listConfig : {
						minWidth : 600
					},
					bind : {
					store : '{eorEmployeeADocumentsList}'
					},
					name : 'documentA'
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth : 300,
					reference : 'listAIssuingAuthority',
					name : 'issuingAuthorityA'
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					reference : 'listADocumentNumber',
					name : 'documentNumberA'
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					format : Helper.getDefaultDateFormat(),
					anchor : '40%',
					maxWidth:300,
					reference : 'listAExpiryDate',
					name : 'expiryDateA'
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
					valueField : 'documentId',
					displayField : 'documentDescription',
					queryMode : 'local',
//					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					reference : 'listBDocumentCombo',
					listeners : {
						select : 'onComboBSelect'
					},
					listConfig : {
						minWidth : 600
					},
					bind : {
						store : '{eorEmployeeBDocumentsList}'
					},
					name : 'documentB'
				},
				/*{
					xtype : 'displayfield',
					fieldLabel : 'Description',
					cls : 'displayfieldCls',
					labelWidth : 90,
					reference : 'descriptionDisplayField',
					name : 'documentDescription'
				},*/
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					reference : 'listBIssuingAuthority',
					name : 'issuingAuthorityB'
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					reference : 'listBDocumentNumber',
					name : 'documentNumberB'
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					anchor : '40%',
					format : Helper.getDefaultDateFormat(),
					maxWidth:300,
					reference : 'listBExpiryDate',
					name : 'expiryDateB'
				},
				{
					xtype : 'label',
					html : "<br>List C - Document that Establish Employment Eligibility"
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'List C Document',
					valueField : 'documentId',
					displayField : 'documentDescription',
					queryMode : 'local',
//					forceSelection : true,
					anchor : '40%',
					maxWidth:300,
					margin : '5 0 0 0',
					reference : 'listCDocumentCombo',
					listeners : {
						select : 'onComboCSelect'
					},
					listConfig : {
						minWidth : 600
					},
					bind : {
						store : '{eorEmployeeCDocumentsList}'
					},
					name : 'documentC'
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Issuing Authority',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					reference : 'listCIssuingAuthority',
					name : 'issuingAuthorityC'
				},
				{
					xtype : 'customtextfield',
					fieldLabel : 'Document #',
					margin : '5 0 0 0',
					anchor : '40%',
					maxWidth:300,
					reference : 'listCDocumentNumber',
					name : 'documentNumberC'
				},
				{
					xtype : 'datefield',
					fieldLabel : 'Expiration Date',
					margin : '5 0 0 0',
					anchor : '40%',
					format : Helper.getDefaultDateFormat(),
					maxWidth:300,
					reference : 'listCExpiryDate',
					name : 'expiryDateC'
				},
				{
					xtype : 'container',
					layout : 'hbox',
					padding : '5 5 0 0',
					// anchor : '80%',
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Updated Userid',
						name : 'userId'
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