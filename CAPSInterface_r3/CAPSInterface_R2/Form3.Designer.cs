namespace CAPSCSVInterface
{
    partial class frmMultipleWorksheets
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.lvPickList = new System.Windows.Forms.ListView();
            this.btnProceed = new System.Windows.Forms.Button();
            this.btnCancel = new System.Windows.Forms.Button();
            this.SuspendLayout();
            // 
            // lvPickList
            // 
            this.lvPickList.CheckBoxes = true;
            this.lvPickList.Location = new System.Drawing.Point(0, 2);
            this.lvPickList.Name = "lvPickList";
            this.lvPickList.Size = new System.Drawing.Size(225, 246);
            this.lvPickList.TabIndex = 0;
            this.lvPickList.UseCompatibleStateImageBehavior = false;
            this.lvPickList.View = System.Windows.Forms.View.Details;
            // 
            // btnProceed
            // 
            this.btnProceed.Location = new System.Drawing.Point(25, 254);
            this.btnProceed.Name = "btnProceed";
            this.btnProceed.Size = new System.Drawing.Size(75, 23);
            this.btnProceed.TabIndex = 1;
            this.btnProceed.Text = "C&ontinue";
            this.btnProceed.UseVisualStyleBackColor = true;
            // 
            // btnCancel
            // 
            this.btnCancel.Location = new System.Drawing.Point(107, 255);
            this.btnCancel.Name = "btnCancel";
            this.btnCancel.Size = new System.Drawing.Size(75, 23);
            this.btnCancel.TabIndex = 2;
            this.btnCancel.Text = "&Close";
            this.btnCancel.UseVisualStyleBackColor = true;
            // 
            // frmMultipleWorksheets
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(227, 281);
            this.Controls.Add(this.btnCancel);
            this.Controls.Add(this.btnProceed);
            this.Controls.Add(this.lvPickList);
            this.Name = "frmMultipleWorksheets";
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.ListView lvPickList;
        private System.Windows.Forms.Button btnProceed;
        private System.Windows.Forms.Button btnCancel;


    }
}