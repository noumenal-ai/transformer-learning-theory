"""Plot only recorded full-matrix parity results; no new numerical experiment."""
from pathlib import Path
import json
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

root=Path(__file__).resolve().parent
d=json.loads((root/'run1/mechanism_confirmation.json').read_text())
rows={r['dtype']:r for r in d['full_forward_cases']
      if r['k']==4096 and r['mask']=='full' and r['block_size']==128}
fig,axes=plt.subplots(1,2,figsize=(12.4,4.9),gridspec_kw={'width_ratios':[1.65,1]})
colors={'float64':'#1f5fbf','float32':'#d45b24'}
for offset,dtype in [(-.18,'float64'),(.18,'float32')]:
    a=[p for p in rows[dtype]['near_target'] if abs(p['j']-4096)<=4]
    axes[0].bar(np.array([p['j']-4096 for p in a])+offset,[p['weight'] for p in a],
                width=.35,color=colors[dtype],label=dtype)
axes[0].set(xlabel='Position relative to target count: j − k',ylabel='Second-layer query attention weight',
            title='The target loses its unique maximum',xticks=range(-4,5),ylim=(0,.88))
axes[0].legend(frameon=False)
axes[0].text(.5,-.22,'Parity labels alternate −1, +1; target k=4096 has label −1.',
             transform=axes[0].transAxes,ha='center',fontsize=9,color='#42546a')
values=[rows[x]['signed_margin'] for x in ['float64','float32']]
axes[1].barh(['float64','float32'],values,color=[colors[x] for x in ['float64','float32']],height=.45)
axes[1].axvline(0,color='#42546a',lw=1)
axes[1].set(xlabel='Signed output margin',title='The float32 answer changes sign',xlim=(-.17,.69))
for y,(dtype,v) in enumerate(zip(['float64','float32'],values)):
    axes[1].text(.025 if v>0 else .05,y,f'{v:+.6f}',va='center',ha='left',fontsize=10,
                 color='white' if v>0 else colors[dtype],fontweight='bold')
for ax in axes:
    ax.spines[['top','right']].set_visible(False)
    ax.grid(axis='y' if ax is axes[0] else 'x',alpha=.17)
    ax.set_axisbelow(True)
fig.suptitle('Full seven-coordinate attention: a measured precision boundary',x=.04,y=.99,ha='left',fontsize=15,fontweight='bold')
fig.text(.04,.915,'n = 8,192 · k = 4,096 · λ = 2 · one head per layer · all token states executed',fontsize=10,color='#42546a')
fig.text(.04,.015,'CPU NumPy/OpenBLAS; 128-query blocks. Constructed weights, no training. One selected case; no general float32 impossibility claim.',fontsize=9,color='#42546a')
fig.subplots_adjust(left=.075,right=.97,top=.79,bottom=.26,wspace=.38)
fig.savefig(root/'matrix_precision_boundary.png',dpi=200)
fig.savefig(root/'matrix_precision_boundary.svg')
(root/'figure_data.json').write_text(json.dumps({'scope':'Recorded full all-token forward, full mask, block128','float32':rows['float32'],'float64':rows['float64']},indent=2)+'\n')
