/**
 * This class is the main view for the application. It is specified in app.js as the "autoCreateViewport" property. 
 * That setting automatically applies the "viewport" plugin to promote that instance of this class to the body element.
 * 
 * TODO - Replace this content of this view to suite the needs of your application.
 */
Ext.define('CapsPay.view.main.MainController', {
	extend : 'Ext.app.ViewController',
	requires : ['CapsPay.view.routing.Routes'],
	mixins : ['CapsPay.view.routing.Routes'],
	alias : 'controller.main',
	routes : {
		'!:tab' : 'processRoutes'
	},
	
	init: function() {
		var controller = this,
			centerTabPanel = controller.lookupReference('centerTabPanel');		
		// For now just implementing the Ctrl + S functionality in Hourcard and CrewTimecards.
		// In order to add default save action in any form just add defaultSaveHandler pointing it to the reference of the btn to be clicked.
		var mapKeys = new Ext.util.KeyMap(Ext.getDoc(), {	        
	        key: 83, //You can also put multiple keys in an array, 
	        ctrl: true,	        
	        fn: function (key, e) {
	        	if (key === 83) {
	        		var activeTab = centerTabPanel.getActiveTab();	        		
	        		if (activeTab) {
	        			var activeTabCtrlr = activeTab.getController();	        		
		        		if (activeTab.defaultSaveHandler) {
		        			var defaultSaveBtn = activeTabCtrlr.lookupReference(activeTab.defaultSaveHandler);
		        			if (defaultSaveBtn && !defaultSaveBtn.isHidden() && !defaultSaveBtn.isDisabled()) {
		        				defaultSaveBtn.click(e);
		        			}
		        			e.preventDefault();
		        			return;
		        		}	  
	        		}
	        	}
	        }
		});
	}
});
