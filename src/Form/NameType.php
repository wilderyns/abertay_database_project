<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\HiddenType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class NameType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder->add('name', TextType::class, [
            'label' => $options['name_label'],
            'attr' => ['maxlength' => 150],
            'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 150)],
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
            'name_label' => 'Name',
        ]);

        $resolver->setAllowedTypes('editing', 'bool');
        $resolver->setAllowedTypes('name_label', 'string');
    }
}
