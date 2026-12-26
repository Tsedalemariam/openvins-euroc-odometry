import numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
g = np.loadtxt('/data/results/gt.tum'); e = np.loadtxt('/data/results/est.tum')
e = e[(e[:,0] >= g[0,0]) & (e[:,0] <= g[-1,0])]
e = e[e[:,0]-e[0,0] < 128]; t = e[:,0]
G = np.column_stack([np.interp(t, g[:,0], g[:,i]) for i in (1,2,3)]); E = e[:,1:4]
U, _, Vt = np.linalg.svd((G - G.mean(0)).T @ (E - E.mean(0)))
S = np.diag([1, 1, np.sign(np.linalg.det(U @ Vt))])
A = (E - E.mean(0)) @ (U @ S @ Vt).T + G.mean(0)
err = np.linalg.norm(A - G, axis=1); s = t - t[0]
fig, ax = plt.subplots(1, 2, figsize=(12, 5))
ax[0].plot(G[:,0], G[:,1], 'k--', label='ground truth'); ax[0].plot(A[:,0], A[:,1], label='OpenVINS')
ax[0].set(xlabel='x (m)', ylabel='y (m)', title='Trajectory, top view (SE(3) aligned)'); ax[0].axis('equal'); ax[0].legend()
ax[1].plot(s, err); ax[1].set(xlabel='time (s)', ylabel='position error (m)', title='Error over time')
plt.tight_layout(); plt.savefig('/data/results/trajectory_to128s.png', dpi=200)
print('rmse %.3f m, max %.3f m at t = %.1f s' % (np.sqrt(np.mean(err**2)), err.max(), s[err.argmax()]))
