namespace CAPSCSVInterface
{
    partial class BarryFialkCostcode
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
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.btnSetAllTier = new System.Windows.Forms.Button();
            this.cmdUpdateAll = new System.Windows.Forms.Button();
            this.label2 = new System.Windows.Forms.Label();
            this.txtWorkZipCode = new System.Windows.Forms.TextBox();
            this.LOCALCODE = new System.Windows.Forms.Label();
            this.txtTier = new System.Windows.Forms.TextBox();
            this.txtWorkLocalCode = new System.Windows.Forms.TextBox();
            this.STATE = new System.Windows.Forms.Label();
            this.AMCostcode = new System.Windows.Forms.Label();
            this.UPDATE = new System.Windows.Forms.Button();
            this.ExcelCostCode = new System.Windows.Forms.Label();
            this.txtOutgoingCostCode = new System.Windows.Forms.TextBox();
            this.txtIncomingCostCode = new System.Windows.Forms.TextBox();
            this.txtWorkState = new System.Windows.Forms.TextBox();
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.LAST = new System.Windows.Forms.Button();
            this.DOWN = new System.Windows.Forms.Button();
            this.UP = new System.Windows.Forms.Button();
            this.FIRST = new System.Windows.Forms.Button();
            this.REFRESH = new System.Windows.Forms.Button();
            this.DONE = new System.Windows.Forms.Button();
            this.Rowno = new System.Windows.Forms.Label();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.tabCostCodes = new System.Windows.Forms.TabPage();
            this.dgvIncomingCostCodes = new System.Windows.Forms.DataGridView();
            this.tabProjectLocations = new System.Windows.Forms.TabPage();
            this.dgvProjectLocations = new System.Windows.Forms.DataGridView();
            this.groupBox1.SuspendLayout();
            this.groupBox2.SuspendLayout();
            this.tabControl1.SuspendLayout();
            this.tabCostCodes.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvIncomingCostCodes)).BeginInit();
            this.tabProjectLocations.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvProjectLocations)).BeginInit();
            this.SuspendLayout();
            // 
            // groupBox1
            // 
            this.groupBox1.Controls.Add(this.btnSetAllTier);
            this.groupBox1.Controls.Add(this.cmdUpdateAll);
            this.groupBox1.Controls.Add(this.label2);
            this.groupBox1.Controls.Add(this.txtWorkZipCode);
            this.groupBox1.Controls.Add(this.LOCALCODE);
            this.groupBox1.Controls.Add(this.txtTier);
            this.groupBox1.Controls.Add(this.txtWorkLocalCode);
            this.groupBox1.Controls.Add(this.STATE);
            this.groupBox1.Controls.Add(this.AMCostcode);
            this.groupBox1.Controls.Add(this.UPDATE);
            this.groupBox1.Controls.Add(this.ExcelCostCode);
            this.groupBox1.Controls.Add(this.txtOutgoingCostCode);
            this.groupBox1.Controls.Add(this.txtIncomingCostCode);
            this.groupBox1.Controls.Add(this.txtWorkState);
            this.groupBox1.Location = new System.Drawing.Point(12, 12);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(795, 82);
            this.groupBox1.TabIndex = 0;
            this.groupBox1.TabStop = false;
            this.groupBox1.Text = "ENTER DATA HERE";
            this.groupBox1.Visible = false;
            // 
            // btnSetAllTier
            // 
            this.btnSetAllTier.Location = new System.Drawing.Point(361, 20);
            this.btnSetAllTier.Name = "btnSetAllTier";
            this.btnSetAllTier.Size = new System.Drawing.Size(85, 24);
            this.btnSetAllTier.TabIndex = 13;
            this.btnSetAllTier.Text = "Set all Tier to";
            this.btnSetAllTier.UseVisualStyleBackColor = true;
            this.btnSetAllTier.Click += new System.EventHandler(this.btnSetAllTier_Click);
            // 
            // cmdUpdateAll
            // 
            this.cmdUpdateAll.Location = new System.Drawing.Point(699, 40);
            this.cmdUpdateAll.Name = "cmdUpdateAll";
            this.cmdUpdateAll.Size = new System.Drawing.Size(90, 30);
            this.cmdUpdateAll.TabIndex = 12;
            this.cmdUpdateAll.Text = "Update All";
            this.cmdUpdateAll.UseVisualStyleBackColor = true;
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(452, 25);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(123, 13);
            this.label2.TabIndex = 11;
            this.label2.Text = "Work Location Zip Code";
            // 
            // txtWorkZipCode
            // 
            this.txtWorkZipCode.Location = new System.Drawing.Point(450, 46);
            this.txtWorkZipCode.Name = "txtWorkZipCode";
            this.txtWorkZipCode.Size = new System.Drawing.Size(113, 20);
            this.txtWorkZipCode.TabIndex = 10;
            // 
            // LOCALCODE
            // 
            this.LOCALCODE.AutoSize = true;
            this.LOCALCODE.Location = new System.Drawing.Point(629, 20);
            this.LOCALCODE.Name = "LOCALCODE";
            this.LOCALCODE.Size = new System.Drawing.Size(74, 13);
            this.LOCALCODE.TabIndex = 7;
            this.LOCALCODE.Text = "LOCAL CODE";
            this.LOCALCODE.Visible = false;
            this.LOCALCODE.Click += new System.EventHandler(this.LOCALCODE_Click);
            // 
            // txtTier
            // 
            this.txtTier.Location = new System.Drawing.Point(372, 46);
            this.txtTier.Name = "txtTier";
            this.txtTier.Size = new System.Drawing.Size(72, 20);
            this.txtTier.TabIndex = 3;
            // 
            // txtWorkLocalCode
            // 
            this.txtWorkLocalCode.AcceptsTab = true;
            this.txtWorkLocalCode.Location = new System.Drawing.Point(632, 47);
            this.txtWorkLocalCode.Name = "txtWorkLocalCode";
            this.txtWorkLocalCode.Size = new System.Drawing.Size(61, 20);
            this.txtWorkLocalCode.TabIndex = 2;
            this.txtWorkLocalCode.Visible = false;
            // 
            // STATE
            // 
            this.STATE.AutoSize = true;
            this.STATE.Location = new System.Drawing.Point(581, 25);
            this.STATE.Name = "STATE";
            this.STATE.Size = new System.Drawing.Size(42, 13);
            this.STATE.TabIndex = 6;
            this.STATE.Text = "STATE";
            this.STATE.Visible = false;
            // 
            // AMCostcode
            // 
            this.AMCostcode.AutoSize = true;
            this.AMCostcode.Location = new System.Drawing.Point(195, 26);
            this.AMCostcode.Name = "AMCostcode";
            this.AMCostcode.Size = new System.Drawing.Size(76, 13);
            this.AMCostcode.TabIndex = 5;
            this.AMCostcode.Text = "A/M Costcode";
            // 
            // UPDATE
            // 
            this.UPDATE.Location = new System.Drawing.Point(699, 8);
            this.UPDATE.Name = "UPDATE";
            this.UPDATE.Size = new System.Drawing.Size(90, 30);
            this.UPDATE.TabIndex = 4;
            this.UPDATE.Text = "UPDATE";
            this.UPDATE.UseVisualStyleBackColor = true;
            this.UPDATE.Click += new System.EventHandler(this.UPDATE_Click);
            // 
            // ExcelCostCode
            // 
            this.ExcelCostCode.AutoSize = true;
            this.ExcelCostCode.Location = new System.Drawing.Point(30, 26);
            this.ExcelCostCode.Name = "ExcelCostCode";
            this.ExcelCostCode.Size = new System.Drawing.Size(79, 13);
            this.ExcelCostCode.TabIndex = 4;
            this.ExcelCostCode.Text = "ExcelCostCode";
            // 
            // txtOutgoingCostCode
            // 
            this.txtOutgoingCostCode.AcceptsTab = true;
            this.txtOutgoingCostCode.Location = new System.Drawing.Point(198, 46);
            this.txtOutgoingCostCode.Name = "txtOutgoingCostCode";
            this.txtOutgoingCostCode.Size = new System.Drawing.Size(168, 20);
            this.txtOutgoingCostCode.TabIndex = 0;
            // 
            // txtIncomingCostCode
            // 
            this.txtIncomingCostCode.BackColor = System.Drawing.SystemColors.MenuBar;
            this.txtIncomingCostCode.Font = new System.Drawing.Font("Microsoft Sans Serif", 9.75F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.txtIncomingCostCode.Location = new System.Drawing.Point(33, 46);
            this.txtIncomingCostCode.Multiline = true;
            this.txtIncomingCostCode.Name = "txtIncomingCostCode";
            this.txtIncomingCostCode.Size = new System.Drawing.Size(159, 20);
            this.txtIncomingCostCode.TabIndex = 4;
            this.txtIncomingCostCode.TextChanged += new System.EventHandler(this.textBox1_TextChanged);
            // 
            // txtWorkState
            // 
            this.txtWorkState.AcceptsTab = true;
            this.txtWorkState.Location = new System.Drawing.Point(569, 46);
            this.txtWorkState.Name = "txtWorkState";
            this.txtWorkState.Size = new System.Drawing.Size(58, 20);
            this.txtWorkState.TabIndex = 1;
            this.txtWorkState.Visible = false;
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.LAST);
            this.groupBox2.Controls.Add(this.DOWN);
            this.groupBox2.Controls.Add(this.UP);
            this.groupBox2.Controls.Add(this.FIRST);
            this.groupBox2.Location = new System.Drawing.Point(691, 117);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(116, 170);
            this.groupBox2.TabIndex = 1;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "Navigation";
            this.groupBox2.Visible = false;
            // 
            // LAST
            // 
            this.LAST.Location = new System.Drawing.Point(22, 128);
            this.LAST.Name = "LAST";
            this.LAST.Size = new System.Drawing.Size(75, 23);
            this.LAST.TabIndex = 3;
            this.LAST.Text = "LAST";
            this.LAST.UseVisualStyleBackColor = true;
            this.LAST.Click += new System.EventHandler(this.LAST_Click);
            // 
            // DOWN
            // 
            this.DOWN.Location = new System.Drawing.Point(22, 91);
            this.DOWN.Name = "DOWN";
            this.DOWN.Size = new System.Drawing.Size(75, 23);
            this.DOWN.TabIndex = 2;
            this.DOWN.Text = "DOWN";
            this.DOWN.UseVisualStyleBackColor = true;
            this.DOWN.Click += new System.EventHandler(this.DOWN_Click);
            // 
            // UP
            // 
            this.UP.Location = new System.Drawing.Point(22, 61);
            this.UP.Name = "UP";
            this.UP.Size = new System.Drawing.Size(75, 23);
            this.UP.TabIndex = 1;
            this.UP.Text = "UP";
            this.UP.UseVisualStyleBackColor = true;
            this.UP.Click += new System.EventHandler(this.UP_Click);
            // 
            // FIRST
            // 
            this.FIRST.Location = new System.Drawing.Point(22, 31);
            this.FIRST.Name = "FIRST";
            this.FIRST.Size = new System.Drawing.Size(75, 23);
            this.FIRST.TabIndex = 0;
            this.FIRST.Text = "FIRST";
            this.FIRST.UseVisualStyleBackColor = true;
            this.FIRST.Click += new System.EventHandler(this.FIRST_Click);
            // 
            // REFRESH
            // 
            this.REFRESH.Location = new System.Drawing.Point(61, 100);
            this.REFRESH.Name = "REFRESH";
            this.REFRESH.Size = new System.Drawing.Size(84, 40);
            this.REFRESH.TabIndex = 2;
            this.REFRESH.Text = "REFRESH";
            this.REFRESH.UseVisualStyleBackColor = true;
            this.REFRESH.Visible = false;
            this.REFRESH.Click += new System.EventHandler(this.REFRESH_Click);
            // 
            // DONE
            // 
            this.DONE.Location = new System.Drawing.Point(713, 317);
            this.DONE.Name = "DONE";
            this.DONE.Size = new System.Drawing.Size(75, 81);
            this.DONE.TabIndex = 4;
            this.DONE.Text = "DONE";
            this.DONE.UseVisualStyleBackColor = true;
            this.DONE.Click += new System.EventHandler(this.DONE_Click);
            this.DONE.MouseClick += new System.Windows.Forms.MouseEventHandler(this.DONE_MouseClick);
            // 
            // Rowno
            // 
            this.Rowno.AutoSize = true;
            this.Rowno.Location = new System.Drawing.Point(33, 461);
            this.Rowno.Name = "Rowno";
            this.Rowno.Size = new System.Drawing.Size(46, 13);
            this.Rowno.TabIndex = 5;
            this.Rowno.Text = "Row No";
            this.Rowno.Click += new System.EventHandler(this.Rowno_Click);
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.tabCostCodes);
            this.tabControl1.Controls.Add(this.tabProjectLocations);
            this.tabControl1.Location = new System.Drawing.Point(12, 131);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(673, 312);
            this.tabControl1.TabIndex = 7;
            // 
            // tabCostCodes
            // 
            this.tabCostCodes.Controls.Add(this.dgvIncomingCostCodes);
            this.tabCostCodes.Location = new System.Drawing.Point(4, 22);
            this.tabCostCodes.Name = "tabCostCodes";
            this.tabCostCodes.Padding = new System.Windows.Forms.Padding(3);
            this.tabCostCodes.Size = new System.Drawing.Size(665, 286);
            this.tabCostCodes.TabIndex = 1;
            this.tabCostCodes.Text = "Cost Codes";
            this.tabCostCodes.UseVisualStyleBackColor = true;
            // 
            // dgvIncomingCostCodes
            // 
            this.dgvIncomingCostCodes.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvIncomingCostCodes.Location = new System.Drawing.Point(6, 6);
            this.dgvIncomingCostCodes.Name = "dgvIncomingCostCodes";
            this.dgvIncomingCostCodes.Size = new System.Drawing.Size(653, 277);
            this.dgvIncomingCostCodes.TabIndex = 0;
            this.dgvIncomingCostCodes.CellClick += new System.Windows.Forms.DataGridViewCellEventHandler(this.dgvIncomingCostCodes_CellClick);
            // 
            // tabProjectLocations
            // 
            this.tabProjectLocations.Controls.Add(this.dgvProjectLocations);
            this.tabProjectLocations.Location = new System.Drawing.Point(4, 22);
            this.tabProjectLocations.Name = "tabProjectLocations";
            this.tabProjectLocations.Padding = new System.Windows.Forms.Padding(3);
            this.tabProjectLocations.Size = new System.Drawing.Size(665, 286);
            this.tabProjectLocations.TabIndex = 2;
            this.tabProjectLocations.Text = "Project Locations";
            this.tabProjectLocations.UseVisualStyleBackColor = true;
            // 
            // dgvProjectLocations
            // 
            this.dgvProjectLocations.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvProjectLocations.Location = new System.Drawing.Point(3, 6);
            this.dgvProjectLocations.Name = "dgvProjectLocations";
            this.dgvProjectLocations.Size = new System.Drawing.Size(659, 274);
            this.dgvProjectLocations.TabIndex = 0;
            // 
            // BarryFialkCostcode
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(819, 483);
            this.Controls.Add(this.tabControl1);
            this.Controls.Add(this.Rowno);
            this.Controls.Add(this.DONE);
            this.Controls.Add(this.REFRESH);
            this.Controls.Add(this.groupBox2);
            this.Controls.Add(this.groupBox1);
            this.Name = "BarryFialkCostcode";
            this.Text = "Barry Fialk Cost Codes Update";
            this.Load += new System.EventHandler(this.barrycostcode_Load_1);
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.groupBox2.ResumeLayout(false);
            this.tabControl1.ResumeLayout(false);
            this.tabCostCodes.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.dgvIncomingCostCodes)).EndInit();
            this.tabProjectLocations.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.dgvProjectLocations)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.TextBox txtWorkLocalCode;
        private System.Windows.Forms.TextBox txtWorkState;
        private System.Windows.Forms.TextBox txtOutgoingCostCode;
        private System.Windows.Forms.TextBox txtIncomingCostCode;
        private System.Windows.Forms.Button LAST;
        private System.Windows.Forms.Button DOWN;
        private System.Windows.Forms.Button UP;
        private System.Windows.Forms.Button FIRST;
        private System.Windows.Forms.Button REFRESH;
        private System.Windows.Forms.Button UPDATE;
        private System.Windows.Forms.Button DONE;
        private System.Windows.Forms.Label Rowno;
        private System.Windows.Forms.Label LOCALCODE;
        private System.Windows.Forms.Label STATE;
        private System.Windows.Forms.Label AMCostcode;
        private System.Windows.Forms.Label ExcelCostCode;
        private System.Windows.Forms.TextBox txtTier;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage tabCostCodes;
        private System.Windows.Forms.DataGridView dgvIncomingCostCodes;
        private System.Windows.Forms.TabPage tabProjectLocations;
        private System.Windows.Forms.DataGridView dgvProjectLocations;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.TextBox txtWorkZipCode;
        private System.Windows.Forms.Button cmdUpdateAll;
        private System.Windows.Forms.Button btnSetAllTier;

      
    }
}