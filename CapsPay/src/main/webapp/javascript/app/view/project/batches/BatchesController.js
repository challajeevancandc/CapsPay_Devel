/**
* view controller of Batches view
* @author svangara
*/

Ext.define('CapsPay.view.project.batches.BatchesController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-batches-viewctrl',
    requires : ['CapsPay.view.project.batches.SignatorySearchWin'],
    onFindSignatoryBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.project.batches.SignatorySearchWin');
    }
});
