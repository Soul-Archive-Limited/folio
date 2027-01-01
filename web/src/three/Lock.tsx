import { useEffect, useMemo, useRef } from 'react';
import { useFrame, useThree } from '@react-three/fiber';
import * as THREE from 'three';
import { damp, flatShape, roundedRect, shadowTexture, slab, studioEnvironment } from './shapes.ts';
import type { SceneInput } from './input.ts';

/**
 * The privacy section's lock: a teal body and a steel shackle that swings shut as you scroll
 * (`input.scroll` 0 = open, 1 = closed). Built from primitives; no model file. Like a real one,
 * it lifts first and then turns: the long left leg never leaves the body, the short right one
 * turns only once it is clear of it.
 */
const BW = 1.5;
const BH = 1.2;
const LEG = 0.43;
const TUBE = 0.095;
const LONG = -0.35;
const SHORT = 0.2;
const LIFT = 0.34;

function shackleCurve() {
  const points: THREE.Vector3[] = [];
  for (let y = LONG; y < 0.89; y += 0.125) points.push(new THREE.Vector3(-LEG, y, 0));
  points.push(new THREE.Vector3(-LEG, 0.9, 0));
  for (let i = 1; i < 24; i += 1) {
    const a = Math.PI - (i / 24) * Math.PI;
    points.push(new THREE.Vector3(Math.cos(a) * LEG, 0.9 + Math.sin(a) * LEG, 0));
  }
  for (let y = 0.9; y > SHORT - 0.01; y -= 0.1) points.push(new THREE.Vector3(LEG, y, 0));
  return new THREE.CatmullRomCurve3(points, false, 'centripetal');
}

function keyholeGeometry() {
  const s = new THREE.Shape();
  s.absarc(0, 0.06, 0.1, 0, Math.PI * 2, false);
  const stem = roundedRect(0.08, 0.26, 0.03);
  const stemGeometry = new THREE.ShapeGeometry(stem, 8);
  stemGeometry.translate(0, -0.14, 0);
  return [new THREE.ShapeGeometry(s, 32), stemGeometry];
}

export function Lock({ dark, input }: { dark: boolean; input: SceneInput }) {
  const group = useRef<THREE.Group>(null);
  const shackle = useRef<THREE.Group>(null);
  const { gl, scene } = useThree();

  useEffect(() => {
    const env = studioEnvironment(gl);
    scene.environment = env;
    return () => env.dispose();
  }, [gl, scene]);

  const parts = useMemo(() => ({
    body: slab(BW, BH, 0.22, 0.56, 0.07),
    tube: new THREE.TubeGeometry(shackleCurve(), 120, TUBE, 20, false),
    tip: new THREE.SphereGeometry(TUBE, 20, 12),
    keyhole: keyholeGeometry(),
    plate: flatShape(BW - 0.36, BH - 0.36, 0.14),
    shadow: shadowTexture(),
  }), []);

  // Starts closed, like the picture it replaces, then opens.
  const progress = useRef(1);
  useFrame((state, delta) => {
    const dt = Math.min(delta, 1 / 20);
    const t = state.clock.elapsedTime;
    progress.current = damp(progress.current, input.scroll, 7, dt);
    const p = progress.current;
    const open = 1 - p;
    if (shackle.current) {
      shackle.current.position.y = BH / 2 - 0.42 + THREE.MathUtils.smoothstep(open, 0, 0.5) * LIFT;
      shackle.current.rotation.y = -THREE.MathUtils.smoothstep(open, 0.45, 1) * 1.25;
    }
    const g = group.current;
    if (g) {
      g.rotation.y = damp(g.rotation.y, 0.55 * open - 0.18 + input.px * 0.3, 3.5, dt);
      g.rotation.x = damp(g.rotation.x, 0.12 + input.py * 0.12, 3.5, dt);
      g.position.y = Math.sin(t * 0.8) * 0.035 - 0.15;
    }
  });

  // Teal, as the site's dark palette (19 Dec 2026), not Ink's indigo.
  const body = dark ? '#0e6f70' : '#0b6f71';
  const steel = dark ? '#c9c7c3' : '#dcd9d4';
  return (
    <>
      <group ref={group}>
        <mesh geometry={parts.body}>
          <meshStandardMaterial color={body} roughness={0.42} metalness={0.05} envMapIntensity={0.55} />
        </mesh>
        <mesh geometry={parts.plate} position={[0, 0, 0.2801]}>
          <meshStandardMaterial color={body} roughness={0.55} metalness={0} envMapIntensity={0.5} />
        </mesh>
        {parts.keyhole.map((geometry, i) => (
          <mesh key={i} geometry={geometry} position={[0, 0, 0.2806]}>
            <meshBasicMaterial color="#06201f" />
          </mesh>
        ))}
        {/* The pivot sits on the left leg, so the shackle swings open the way a real one does. */}
        <group ref={shackle} position={[-LEG, BH / 2 - 0.08, 0]}>
          <mesh geometry={parts.tube} position={[LEG, 0, 0]}>
            <meshStandardMaterial color={steel} metalness={1} roughness={0.22} />
          </mesh>
          {/* The short leg's rounded end: the tube itself is hollow. */}
          <mesh geometry={parts.tip} position={[LEG * 2, SHORT, 0]}>
            <meshStandardMaterial color={steel} metalness={1} roughness={0.22} />
          </mesh>
        </group>
      </group>
      <mesh position={[0, -BH / 2 - 0.42, 0]} rotation={[-Math.PI / 2, 0, 0]} scale={[2.2, 0.9, 1]}>
        <planeGeometry args={[1, 1]} />
        <meshBasicMaterial map={parts.shadow} transparent depthWrite={false} opacity={dark ? 0.9 : 0.6} />
      </mesh>
    </>
  );
}
