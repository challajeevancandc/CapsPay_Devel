/**
 * Main -> EOR - Invoice form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesForm', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-adjusttaxes-eortaxesform',
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		margin : '0 0 0 10'
	},
	items : [{
		xtype : 'grid',
		reference : 'adujustTaxesNoteGrid',
		modelName : 'CapsPay.model.common.Notes',
		margin : '10 0 0 0',
		// width : '85%',
		height : 100,
		border : true,
		autoScroll : true,
		columns : [ {
			text : 'Comment',
			dataIndex : 'note',
			flex : 1,
			minWidth : 350
		}, {
			text : 'By',
			dataIndex : 'userId',
			// flex : 1,
			minWidth : 120
		}, {
			text : 'Date',
			dataIndex : 'updateDatetime',
			// flex : 1,
			minWidth : 120
		} ],
		bind : {
			store : '{adujustTaxesNoteList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onAdujustTaxesNoteSelection'
		}
	},
	{
		xtype : 'form',
		border : false,
		reference : 'adujustTaxesNoteForm',
		url : 'noteController/saveOrUpdateNote',
		items : [ {
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [ {
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateAdujustTaxesNoteBtnClick'// onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearAdujustTaxesBtnClick'
			}, {
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				disabled : true,
				reference : 'deleteAdujustTaxesNote',
				handler : 'onDeleteAdujustTaxesNoteBtnClick'
			} ]
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
			// margin : '5 0 0 0',
			width : '60%',
			height : '20',
			name : 'note',
			allowBlank : false
		}, {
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
		} ]
	} ]

});