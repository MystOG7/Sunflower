import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyBboxPatch, Polygon
from matplotlib.collections import PatchCollection
import matplotlib.animation as animation
from matplotlib import rcParams
import matplotlib.patheffects as path_effects

# Set up the figure with dark coding theme
plt.style.use('dark_background')
fig, ax = plt.subplots(1, 1, figsize=(12, 12), facecolor='#0d1117')
ax.set_facecolor('#0d1117')
ax.set_xlim(-12, 12)
ax.set_ylim(-12, 12)
ax.set_aspect('equal')
ax.axis('off')

# Golden angle for sunflower pattern
golden_angle = np.pi * (3 - np.sqrt(5))

# Color palette - warm sunflower tones
petal_colors = ['#FFD700', '#FFA500', '#FF8C00', '#DAA520', '#B8860B', '#CD853F']
center_colors = ['#8B4513', '#A0522D', '#CD853F', '#D2691E', '#8B4513']

# Store all elements for animation
all_elements = []
code_lines = []

class SunflowerGrower:
    def __init__(self, ax):
        self.ax = ax
        self.frame = 0
        self.total_frames = 120
        self.center_elements = []
        self.petal_elements = []
        self.stem_elements = []
        self.leaf_elements = []
        self.code_elements = []
        
    def draw_stem(self, progress):
        # Draw growing stem
        stem_height = 10 * progress
        if stem_height > 0:
            # Main stem
            stem = plt.Polygon([[-0.15, -10], [0.15, -10], [0.12, -10 + stem_height], [-0.12, -10 + stem_height]], 
                              facecolor='#228B22', edgecolor='#006400', linewidth=1.5, zorder=1)
            self.ax.add_patch(stem)
            self.stem_elements.append(stem)
            
            # Stem texture lines
            for i in range(int(stem_height * 2)):
                y = -10 + i * 0.5
                if y < -10 + stem_height:
                    line = self.ax.plot([-0.05, 0.05], [y, y], color='#32CD32', linewidth=0.5, alpha=0.6, zorder=2)[0]
                    self.stem_elements.append(line)
    
    def draw_leaves(self, progress):
        if progress > 0.3:
            leaf_progress = (progress - 0.3) / 0.7
            # Left leaf
            if leaf_progress > 0:
                t = np.linspace(0, np.pi, 30)
                leaf_scale = 2.5 * min(leaf_progress * 1.5, 1)
                x_left = -0.12 - leaf_scale * np.sin(t) * np.sin(t/2)
                y_left = -6 + leaf_scale * np.cos(t) * 0.6
                leaf_left = plt.Polygon(list(zip(x_left, y_left)), facecolor='#228B22', 
                                       edgecolor='#006400', linewidth=1.5, zorder=3)
                self.ax.add_patch(leaf_left)
                self.leaf_elements.append(leaf_left)
                
                # Leaf vein
                vein_x = np.linspace(-0.12, -0.12 - leaf_scale * 0.7, 10)
                vein_y = np.full_like(vein_x, -6 + leaf_scale * 0.3)
                vein = self.ax.plot(vein_x, vein_y, color='#90EE90', linewidth=1, alpha=0.7, zorder=4)[0]
                self.leaf_elements.append(vein)
            
            # Right leaf (appears later)
            if leaf_progress > 0.3:
                right_progress = (leaf_progress - 0.3) / 0.7
                t = np.linspace(0, np.pi, 30)
                leaf_scale = 2.2 * min(right_progress * 1.5, 1)
                x_right = 0.12 + leaf_scale * np.sin(t) * np.sin(t/2)
                y_right = -4.5 + leaf_scale * np.cos(t) * 0.6
                leaf_right = plt.Polygon(list(zip(x_right, y_right)), facecolor='#32CD32', 
                                        edgecolor='#006400', linewidth=1.5, zorder=3)
                self.ax.add_patch(leaf_right)
                self.leaf_elements.append(leaf_right)
                
                # Leaf vein
                vein_x = np.linspace(0.12, 0.12 + leaf_scale * 0.7, 10)
                vein_y = np.full_like(vein_x, -4.5 + leaf_scale * 0.3)
                vein = self.ax.plot(vein_x, vein_y, color='#90EE90', linewidth=1, alpha=0.7, zorder=4)[0]
                self.leaf_elements.append(vein)
    
    def draw_center(self, progress):
        if progress > 0.4:
            center_progress = (progress - 0.4) / 0.6
            n_seeds = int(200 * center_progress)
            
            # Fibonacci spiral seeds
            for i in range(n_seeds):
                r = 0.12 * np.sqrt(i)
                theta = i * golden_angle
                x = r * np.cos(theta)
                y = r * np.sin(theta)
                
                size = max(0.08, 0.2 - r * 0.015)
                color_idx = i % len(center_colors)
                alpha = min(center_progress * 1.5, 1)
                
                seed = Circle((x, y), size, facecolor=center_colors[color_idx], 
                             edgecolor='#3E2723', linewidth=0.5, alpha=alpha, zorder=10)
                self.ax.add_patch(seed)
                self.center_elements.append(seed)
    
    def draw_petals(self, progress):
        if progress > 0.5:
            petal_progress = (progress - 0.5) / 0.5
            n_petals = int(34 * petal_progress)  # Fibonacci number
            
            for i in range(n_petals):
                angle = i * golden_angle
                layer = i // 8  # Which layer of petals
                
                # Distance from center based on layer
                base_r = 0.5 + layer * 0.8
                max_r = base_r + 2.5
                current_r = base_r + (max_r - base_r) * min(petal_progress * 1.2, 1)
                
                # Petal shape
                petal_width = 0.4 + layer * 0.1
                t = np.linspace(0, 2*np.pi, 30)
                
                # Create petal shape
                px = current_r * np.cos(angle) + petal_width * np.cos(t) * np.sin(angle + np.pi/2)
                py = current_r * np.sin(angle) + petal_width * np.sin(t) * np.cos(angle + np.pi/2)
                
                # More natural petal shape
                petal_length = current_r * 1.2
                petal_width_actual = 0.6 + layer * 0.15
                
                # Define petal as teardrop shape
                t_petal = np.linspace(0, 2*np.pi, 40)
                # Teardrop equation
                px = base_r * np.cos(angle) + petal_length * np.cos(t_petal) * np.cos(angle) - petal_width_actual * np.sin(t_petal) * np.sin(angle)
                py = base_r * np.sin(angle) + petal_length * np.cos(t_petal) * np.sin(angle) + petal_width_actual * np.sin(t_petal) * np.cos(angle)
                
                # Adjust to point outward
                px = base_r * np.cos(angle) + (petal_length * np.cos(t_petal) * np.cos(angle) * 0.8 + petal_width_actual * np.cos(t_petal + np.pi/2) * np.sin(angle) * 0.3)
                py = base_r * np.sin(angle) + (petal_length * np.cos(t_petal) * np.sin(angle) * 0.8 - petal_width_actual * np.cos(t_petal + np.pi/2) * np.cos(angle) * 0.3)
                
                color_idx = (i + layer) % len(petal_colors)
                alpha = min(petal_progress * 1.5, 0.95)
                
                petal = plt.Polygon(list(zip(px, py)), facecolor=petal_colors[color_idx], 
                                   edgecolor='#B8860B', linewidth=0.8, alpha=alpha, zorder=5)
                self.ax.add_patch(petal)
                self.petal_elements.append(petal)
                
                # Add petal highlight
                if i % 3 == 0:
                    highlight = plt.Polygon(list(zip(px * 0.7, py * 0.7)), facecolor='#FFFACD', 
                                           alpha=alpha * 0.3, zorder=6)
                    self.ax.add_patch(highlight)
                    self.petal_elements.append(highlight)
    
    def draw_code_overlay(self, progress):
        if progress > 0.2:
            code_progress = (progress - 0.2) / 0.8
            
            code_snippets = [
                ("# Sunflower Generator", 0.1, '#58a6ff'),
                ("import numpy as np", 0.15, '#ff7b72'),
                ("golden_angle = π * (3 - √5)", 0.25, '#79c0ff'),
                ("for i in range(n_seeds):", 0.35, '#ff7b72'),
                ("    r = 0.12 * √i", 0.42, '#d2a8ff'),
                ("    θ = i * golden_angle", 0.50, '#d2a8ff'),
                ("    x = r * cos(θ)", 0.58, '#a5d6ff'),
                ("    y = r * sin(θ)", 0.66, '#a5d6ff'),
                ("    draw_seed(x, y)", 0.74, '#7ee787'),
                ("# Bloom complete ✿", 0.85, '#ffa657'),
            ]
            
            for code, threshold, color in code_snippets:
                if code_progress > threshold:
                    alpha = min((code_progress - threshold) * 5, 0.85)
                    text = self.ax.text(8.5, 8 - threshold * 18, code, fontsize=11, 
                                       color=color, alpha=alpha, fontfamily='monospace',
                                       fontweight='bold', zorder=100)
                    self.code_elements.append(text)
    
    def update(self, frame):
        # Clear previous elements
        for elem in (self.center_elements + self.petal_elements + 
                     self.stem_elements + self.leaf_elements + self.code_elements):
            if hasattr(elem, 'remove'):
                elem.remove()
        
        self.center_elements = []
        self.petal_elements = []
        self.stem_elements = []
        self.leaf_elements = []
        self.code_elements = []
        
        # Calculate progress with easing
        progress = frame / self.total_frames
        # Ease out cubic
        eased_progress = 1 - (1 - progress) ** 3
        
        self.draw_stem(eased_progress)
        self.draw_leaves(eased_progress)
        self.draw_petals(eased_progress)
        self.draw_center(eased_progress)
        self.draw_code_overlay(eased_progress)
        
        # Title
        if frame == 0:
            self.ax.text(0, 11, '☀️ SUNFLOWER.CODE', fontsize=24, ha='center', 
                        color='#FFD700', fontfamily='monospace', fontweight='bold',
                        path_effects=[path_effects.withStroke(linewidth=3, foreground='#0d1117')])
        
        return []

# Create the sunflower grower
grower = SunflowerGrower(ax)

# Create animation
anim = animation.FuncAnimation(fig, grower.update, frames=grower.total_frames + 20,
                              interval=50, blit=False, repeat=True)

# Save as GIF
output_path = '/mnt/agents/output/sunflower_coding.gif'
anim.save(output_path, writer='pillow', fps=20, dpi=120)

plt.close()
print(f"Animation saved to {output_path}")
