<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\HiddenType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class ProjectType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('name', TextType::class, [
                'label' => 'Project name',
                'attr' => ['maxlength' => 150],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 150)],
            ])
            ->add('department_id', ChoiceType::class, [
                'label' => 'Controlling department',
                'placeholder' => 'Select department',
                'choices' => array_keys($options['departments']),
                'choice_label' => fn($id) => $options['departments'][$id],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('location_id', ChoiceType::class, [
                'label' => 'Location',
                'placeholder' => 'Select location',
                'choices' => array_keys($options['locations']),
                'choice_label' => fn($id) => $options['locations'][$id],
                'constraints' => [new Assert\NotBlank()],
            ]);

        if ($options['editing']) {
            $builder->add('version', HiddenType::class, [
                'constraints' => [new Assert\NotBlank()],
            ]);
        }
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
            'editing' => false,
        ]);

        $resolver->setRequired(['departments', 'locations']);

        $resolver->setAllowedTypes('editing', 'bool');
        $resolver->setAllowedTypes('departments', 'array');
        $resolver->setAllowedTypes('locations', 'array');
    }
}
